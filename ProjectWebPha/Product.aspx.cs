using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using System.Web.Services;
using System.Web;

public partial class Product : System.Web.UI.Page
{
    int PageSize = 9;

    // Property สำหรับเก็บหน้าปัจจุบัน
    int CurrentPage
    {
        get { return ViewState["CurrentPage"] == null ? 1 : (int)ViewState["CurrentPage"]; }
        set { ViewState["CurrentPage"] = value; }
    }

    // Connection String
    string connStr = ConfigurationManager.ConnectionStrings["PhaCs68ConnectionString"].ConnectionString;

    static object NotLogin()
    {
        return new { success = false, message = "NOT_LOGIN" };
    }

    // ================= PAGE LOAD =================
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            LoadCategory();

            string categoryName = Request.QueryString["category"];
            if (!string.IsNullOrEmpty(categoryName))
            {
                ListItem item = ddlFilterCategory.Items.FindByText(categoryName);
                if (item != null)
                {
                    ddlFilterCategory.SelectedValue = item.Value;
                    LoadShopFilter();
                }
                else { LoadShopFilter(); }
            }
            else
            {
                LoadShopFilter(); // ใช้ LoadShopFilter เป็นตัวหลักเพื่อรองรับ Sorting ตั้งแต่เริ่ม
            }
        }
    }

    // ===== โหลดรายชื่อหมวดหมู่ =====
    void LoadCategory()
    {
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            string sql = "SELECT CategoryID, CategoryName FROM Category";
            SqlDataAdapter da = new SqlDataAdapter(sql, conn);
            DataTable dt = new DataTable();
            da.Fill(dt);

            ddlFilterCategory.DataSource = dt;
            ddlFilterCategory.DataTextField = "CategoryName";
            ddlFilterCategory.DataValueField = "CategoryID";
            ddlFilterCategory.DataBind();
            ddlFilterCategory.Items.Insert(0, new ListItem("ทั้งหมด", "0"));
        }
    }

    // ===== ฟังก์ชันเมื่อเปลี่ยนการเรียงลำดับ =====
    protected void ddlSort_SelectedIndexChanged(object sender, EventArgs e)
    {
        CurrentPage = 1; // รีเซ็ตหน้าเมื่อเปลี่ยนการเรียง
        LoadShopFilter();
    }

    // ===== ปุ่มค้นหา =====
    protected void btnFilter_Click(object sender, EventArgs e)
    {
        CurrentPage = 1;
        LoadShopFilter();
    }

    // ===== โหลดสินค้าแบบมีเงื่อนไข (Search + Filter + Sort) =====
    void LoadShopFilter()
    {
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            string sql = @"
            SELECT 
                A.amuletid,
                A.name,
                A.price,
                A.image,
                A.description,
                C.CategoryName,
                A.StockQuantity
            FROM Amulet A
            JOIN Category C ON A.categoryid = C.CategoryID
            WHERE 1=1 ";

            SqlCommand cmd = new SqlCommand();

            // 1. กรองราคา
            int minPrice = string.IsNullOrEmpty(hfMinPrice.Value) ? 0 : Convert.ToInt32(hfMinPrice.Value);
            int maxPrice = string.IsNullOrEmpty(hfMaxPrice.Value) ? 50000 : Convert.ToInt32(hfMaxPrice.Value);
            sql += " AND A.price BETWEEN @minPrice AND @maxPrice ";
            cmd.Parameters.AddWithValue("@minPrice", minPrice);
            cmd.Parameters.AddWithValue("@maxPrice", maxPrice);

            // 2. กรองชื่อ
            if (!string.IsNullOrEmpty(txtSearch.Text))
            {
                sql += " AND A.name LIKE @search ";
                cmd.Parameters.AddWithValue("@search", "%" + txtSearch.Text + "%");
            }

            // 3. กรองหมวดหมู่
            if (ddlFilterCategory.SelectedValue != "0")
            {
                sql += " AND C.CategoryID = @catId ";
                cmd.Parameters.AddWithValue("@catId", ddlFilterCategory.SelectedValue);
            }

            // 4. การเรียงลำดับ (Sorting)
            string sortOrder = ddlSort.SelectedValue;
            switch (sortOrder)
            {
                case "price_asc": sql += " ORDER BY A.price ASC"; break;
                case "price_desc": sql += " ORDER BY A.price DESC"; break;
                case "name_asc": sql += " ORDER BY A.name ASC"; break;
                default: sql += " ORDER BY A.amuletid DESC"; break; // newest/แนะนำ
            }

            cmd.CommandText = sql;
            cmd.Connection = conn;
            SqlDataAdapter da = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            da.Fill(dt);

            // อัปเดตตัวเลขจำนวนรายการทั้งหมด
            litTotalItems.Text = dt.Rows.Count.ToString();

            BindData(dt);
        }
    }

    void BindData(DataTable dt)
    {
        PagedDataSource pds = new PagedDataSource();
        pds.DataSource = dt.DefaultView;
        pds.AllowPaging = true;
        pds.PageSize = PageSize;
        pds.CurrentPageIndex = CurrentPage - 1;

        rptShop.DataSource = pds;
        rptShop.DataBind();

        List<int> pages = new List<int>();
        for (int i = 1; i <= pds.PageCount; i++) { pages.Add(i); }
        rptPaging.DataSource = pages;
        rptPaging.DataBind();
    }

    protected void rptPaging_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "Page")
        {
            CurrentPage = Convert.ToInt32(e.CommandArgument);
            LoadShopFilter();
        }
    }

    // ================= CART SYSTEM (WebMethod) =================
    [WebMethod(EnableSession = true)]
    public static object AddToCart(int amuletId)
    {
        if (HttpContext.Current.Session["UserID"] == null) return NotLogin();
        int userId = Convert.ToInt32(HttpContext.Current.Session["UserID"]);
        string connStr = ConfigurationManager.ConnectionStrings["PhaCs68ConnectionString"].ConnectionString;

        using (SqlConnection conn = new SqlConnection(connStr))
        {
            conn.Open();

            // 1. เช็คสต๊อกคงเหลือ และ จำนวนที่ลูกค้ามีในตะกร้าอยู่แล้ว
            string checkSql = @"
            SELECT A.StockQuantity, ISNULL(C.Quantity, 0) AS CartQty
            FROM Amulet A
            LEFT JOIN Cart C ON A.amuletid = C.AmuletID AND C.UserID = @uid
            WHERE A.amuletid = @aid";

            SqlCommand checkCmd = new SqlCommand(checkSql, conn);
            checkCmd.Parameters.AddWithValue("@uid", userId);
            checkCmd.Parameters.AddWithValue("@aid", amuletId);

            using (SqlDataReader dr = checkCmd.ExecuteReader())
            {
                if (dr.Read())
                {
                    int currentStock = Convert.ToInt32(dr["StockQuantity"]);
                    int cartQty = Convert.ToInt32(dr["CartQty"]);

                    // ถ้าของในตะกร้า + 1 มากกว่า สต๊อกที่มี -> ห้ามเพิ่ม
                    if (cartQty + 1 > currentStock)
                    {
                        return new { success = false, message = "สินค้าหมด หรือ จำนวนสินค้าเกินสต๊อกที่มี" };
                    }
                }
                else
                {
                    return new { success = false, message = "ไม่พบสินค้า" };
                }
            }

            // 2. ถ้าผ่านเงื่อนไข ค่อยทำการ Update/Insert
            string sql = @"
            IF EXISTS (SELECT 1 FROM Cart WHERE UserID=@uid AND AmuletID=@aid)
                UPDATE Cart SET Quantity = Quantity + 1 WHERE UserID=@uid AND AmuletID=@aid
            ELSE
                INSERT INTO Cart(UserID, AmuletID, Quantity) VALUES(@uid, @aid, 1)";

            SqlCommand cmd = new SqlCommand(sql, conn);
            cmd.Parameters.AddWithValue("@uid", userId);
            cmd.Parameters.AddWithValue("@aid", amuletId);
            cmd.ExecuteNonQuery();
        }
        return GetCartCount();
    }

    [WebMethod(EnableSession = true)]
    public static object GetCartCount()
    {
        if (HttpContext.Current.Session["UserID"] == null) return new { count = 0, success = false };
        int userId = Convert.ToInt32(HttpContext.Current.Session["UserID"]);
        string connStr = ConfigurationManager.ConnectionStrings["PhaCs68ConnectionString"].ConnectionString;
        int count = 0;
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            string sql = "SELECT ISNULL(SUM(Quantity), 0) FROM Cart WHERE UserID=@uid";
            SqlCommand cmd = new SqlCommand(sql, conn);
            cmd.Parameters.AddWithValue("@uid", userId);
            conn.Open();
            count = Convert.ToInt32(cmd.ExecuteScalar());
        }
        return new { count = count, success = true };
    }

    [WebMethod(EnableSession = true)]
    public static object GetCartItems()
    {
        if (HttpContext.Current.Session["UserID"] == null) return new List<object>();
        int userId = Convert.ToInt32(HttpContext.Current.Session["UserID"]);
        string connStr = ConfigurationManager.ConnectionStrings["PhaCs68ConnectionString"].ConnectionString;
        List<object> items = new List<object>();
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            string sql = @"SELECT A.amuletid, A.name, A.price, A.image, C.Quantity FROM Cart C 
                           JOIN Amulet A ON C.AmuletID = A.amuletid WHERE C.UserID = @uid";
            SqlCommand cmd = new SqlCommand(sql, conn);
            cmd.Parameters.AddWithValue("@uid", userId);
            conn.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            while (dr.Read())
            {
                items.Add(new
                {
                    id = Convert.ToInt32(dr["amuletid"]),
                    name = dr["name"].ToString(),
                    price = Convert.ToInt32(dr["price"]),
                    image = dr["image"].ToString(),
                    qty = Convert.ToInt32(dr["Quantity"])
                });
            }
        }
        return items;
    }

    [WebMethod(EnableSession = true)]
    public static object UpdateCartQty(int amuletId, int qty)
    {
        if (HttpContext.Current.Session["UserID"] == null) return new { success = false, message = "กรุณาเข้าสู่ระบบก่อนทำรายการ" };

        int userId = Convert.ToInt32(HttpContext.Current.Session["UserID"]);
        string connStr = ConfigurationManager.ConnectionStrings["PhaCs68ConnectionString"].ConnectionString;

        using (SqlConnection conn = new SqlConnection(connStr))
        {
            conn.Open();

            if (qty <= 0)
            {
                // ลบสินค้าออก (กรณีลดจำนวนจนเหลือ 0)
                SqlCommand delCmd = new SqlCommand("DELETE FROM Cart WHERE UserID=@uid AND AmuletID=@aid", conn);
                delCmd.Parameters.AddWithValue("@uid", userId);
                delCmd.Parameters.AddWithValue("@aid", amuletId);
                delCmd.ExecuteNonQuery();
                return new { success = true, action = "remove" };
            }
            else
            {
                // 1. เช็คสต๊อกก่อนอัปเดต
                string checkSql = "SELECT StockQuantity FROM Amulet WHERE amuletid = @aid";
                SqlCommand checkCmd = new SqlCommand(checkSql, conn);
                checkCmd.Parameters.AddWithValue("@aid", amuletId);

                object result = checkCmd.ExecuteScalar();
                int currentStock = (result != null) ? Convert.ToInt32(result) : 0;

                // ============ จุดที่แก้ไข ============
                if (qty > currentStock)
                {
                    // ส่งค่ากลับไปบอก Frontend ว่าไม่สำเร็จ และแจ้งจำนวนที่เหลือ
                    return new
                    {
                        success = false,
                        message = "สินค้าไม่เพียงพอ (มีสินค้าเพียง " + currentStock + " ชิ้น)",
                        maxStock = currentStock // ส่งค่าสต๊อกล่าสุดกลับไปเพื่อให้ Frontend ปรับตัวเลข
                    };
                }
                // ===================================

                // 2. ถ้าสินค้าพอ ให้ทำการอัปเดตตามปกติ
                SqlCommand upCmd = new SqlCommand("UPDATE Cart SET Quantity=@qty WHERE UserID=@uid AND AmuletID=@aid", conn);
                upCmd.Parameters.AddWithValue("@uid", userId);
                upCmd.Parameters.AddWithValue("@aid", amuletId);
                upCmd.Parameters.AddWithValue("@qty", qty);
                upCmd.ExecuteNonQuery();

                return new { success = true, adjustedQty = qty };
            }
        }
    }

    [WebMethod(EnableSession = true)]
    public static void RemoveFromCart(int amuletId)
    {
        if (HttpContext.Current.Session["UserID"] == null) return;
        int userId = Convert.ToInt32(HttpContext.Current.Session["UserID"]);
        string connStr = ConfigurationManager.ConnectionStrings["PhaCs68ConnectionString"].ConnectionString;
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            SqlCommand cmd = new SqlCommand("DELETE FROM Cart WHERE UserID=@uid AND AmuletID=@aid", conn);
            cmd.Parameters.AddWithValue("@uid", userId); cmd.Parameters.AddWithValue("@aid", amuletId);
            conn.Open(); cmd.ExecuteNonQuery();
        }
    }

    [WebMethod(EnableSession = true)]
    public static object CheckLogin()
    {
        return new { loggedIn = HttpContext.Current.Session["UserID"] != null };
    }
}