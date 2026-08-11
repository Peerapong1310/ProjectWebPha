using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;
using System.IO;
using System.Web;
using System.Web.UI; // เพิ่ม namespace นี้สำหรับ PagedDataSource

public partial class Admin_AddProduct : System.Web.UI.Page // เปลี่ยนเป็น System.Web.UI.Page หรือ BasePage ตามที่คุณมี
{
    string connStr = ConfigurationManager
        .ConnectionStrings["PhaCs68ConnectionString"]
        .ConnectionString;

    // 1. เพิ่ม Property สำหรับเก็บหน้าปัจจุบัน (Pagination)
    public int CurrentPage
    {
        get
        {
            if (ViewState["CurrentPage"] == null)
            {
                return 0;
            }
            return Convert.ToInt32(ViewState["CurrentPage"]);
        }
        set
        {
            ViewState["CurrentPage"] = value;
        }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        // 🔐 กัน User เข้า Admin
        if (Session["Role"] == null ||
            !Session["Role"].ToString().Equals("admin", StringComparison.OrdinalIgnoreCase))
        {
            Response.Redirect(ResolveUrl("~/Account/Login.aspx"));
            return;
        }

        if (!IsPostBack)
        {
            LoadCategory();
            LoadProducts();
        }
    }

    // ===== โหลดประเภทพระลง Dropdown =====
    void LoadCategory()
    {
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            string sql = "SELECT CategoryID, CategoryName FROM Category";
            SqlCommand cmd = new SqlCommand(sql, conn);

            conn.Open();
            ddlCategory.DataSource = cmd.ExecuteReader();
            ddlCategory.DataTextField = "CategoryName";
            ddlCategory.DataValueField = "CategoryID";
            ddlCategory.DataBind();
        }

        ddlCategory.Items.Insert(0, new ListItem("-- เลือกประเภทพระ --", ""));
    }

    // ===== โหลดรายการพระทั้งหมด (แก้ไขเพิ่ม Pagination) =====
    void LoadProducts()
    {
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            string sql = @"
                SELECT A.amuletid, A.name, A.price, A.image, A.description, 
                       A.StockQuantity, 
                       C.CategoryName
                FROM Amulet A
                JOIN Category C ON A.CategoryID = C.CategoryID
                ORDER BY A.amuletid DESC";

            SqlDataAdapter da = new SqlDataAdapter(sql, conn);
            DataTable dt = new DataTable();
            da.Fill(dt);

            // --- ส่วนของ Pagination เริ่มต้น ---
            PagedDataSource pg = new PagedDataSource();
            pg.DataSource = dt.DefaultView;
            pg.AllowPaging = true;
            pg.PageSize = 5; // 🔥 กำหนดจำนวนสินค้าต่อหน้า (เช่น 5, 10, 20)
            pg.CurrentPageIndex = CurrentPage;

            // ป้องกัน Error กรณีลบข้อมูลหน้าสุดท้ายจนหมด
            if (pg.PageCount > 0 && CurrentPage >= pg.PageCount)
            {
                CurrentPage = pg.PageCount - 1;
                pg.CurrentPageIndex = CurrentPage;
            }

            // อัปเดตปุ่มและตัวเลขแสดงผล
            lblTotal.Text = dt.Rows.Count.ToString(); // จำนวนทั้งหมด

            // ถ้าไม่มีข้อมูลเลย
            if (dt.Rows.Count > 0)
            {
                lblCurrentPage.Text = (CurrentPage + 1).ToString();
                lblTotalPages.Text = pg.PageCount.ToString();

                btnPrev.Enabled = !pg.IsFirstPage;
                btnNext.Enabled = !pg.IsLastPage;
            }
            else
            {
                lblCurrentPage.Text = "0";
                lblTotalPages.Text = "0";
                btnPrev.Enabled = false;
                btnNext.Enabled = false;
            }

            // Bind ข้อมูลเข้า Repeater
            rptProducts.DataSource = pg;
            rptProducts.DataBind();
            // --- จบส่วน Pagination ---
        }
    }

    // ===== ปุ่มย้อนกลับ / ถัดไป =====
    protected void btnPrev_Click(object sender, EventArgs e)
    {
        CurrentPage -= 1;
        LoadProducts();
    }

    protected void btnNext_Click(object sender, EventArgs e)
    {
        CurrentPage += 1;
        LoadProducts();
    }

    // ===== เพิ่ม / แก้ไข =====
    protected void btnAdd_Click(object sender, EventArgs e)
    {
        string imagePath = "";

        // จัดการรูปภาพ
        if (fuImage.HasFile)
        {
            string fileName = Path.GetFileName(fuImage.FileName);
            string folderPath = Server.MapPath("~/Uploads/");

            if (!Directory.Exists(folderPath))
                Directory.CreateDirectory(folderPath);

            string newFileName = Guid.NewGuid() + "_" + fileName;
            string fullPath = Path.Combine(folderPath, newFileName);

            fuImage.SaveAs(fullPath);
            imagePath = "~/Uploads/" + newFileName;
        }

        using (SqlConnection conn = new SqlConnection(connStr))
        {
            conn.Open();
            string sql;

            // ===== โหมดแก้ไข =====
            if (!string.IsNullOrEmpty(hfEditID.Value))
            {
                sql = @"
                    UPDATE Amulet 
                    SET name=@name,
                        price=@price,
                        StockQuantity=@stock,
                        categoryid=@categoryid,
                        description=@description" +
                        (imagePath != "" ? ", image=@image" : "") +
                    " WHERE amuletid=@id";
            }
            else
            {
                // ===== โหมดเพิ่ม =====
                sql = @"
                    INSERT INTO Amulet (name, price, StockQuantity, categoryid, image, description)
                    VALUES (@name, @price, @stock, @categoryid, @image, @description)";
            }

            SqlCommand cmd = new SqlCommand(sql, conn);

            // แปลงค่า Stock เป็นตัวเลข (ถ้าว่างให้เป็น 0)
            int stockQty = 0;
            int.TryParse(txtStock.Text, out stockQty);

            cmd.Parameters.AddWithValue("@name", txtName.Text);
            cmd.Parameters.AddWithValue("@price", txtPrice.Text);
            cmd.Parameters.AddWithValue("@stock", stockQty);
            cmd.Parameters.AddWithValue("@categoryid", ddlCategory.SelectedValue);
            cmd.Parameters.AddWithValue("@description", txtDesc.Text);

            if (imagePath != "")
                cmd.Parameters.AddWithValue("@image", imagePath);

            if (!string.IsNullOrEmpty(hfEditID.Value))
                cmd.Parameters.AddWithValue("@id", hfEditID.Value);

            cmd.ExecuteNonQuery();
        }

        // เคลียร์ค่า
        hfEditID.Value = "";
        txtName.Text = "";
        txtPrice.Text = "";
        txtStock.Text = "";
        txtDesc.Text = "";
        ddlCategory.SelectedIndex = 0;

        // รีเซ็ตกลับไปหน้าแรก เพื่อให้เห็นข้อมูลใหม่ล่าสุด (เพราะ Order By DESC)
        if (string.IsNullOrEmpty(hfEditID.Value))
        {
            CurrentPage = 0;
        }

        LoadProducts();

        ClientScript.RegisterStartupScript(
            this.GetType(),
            "alert",
            "alert('บันทึกข้อมูลเรียบร้อยแล้ว'); closeModal();",
            true
        );
    }

    // ===== คำสั่งจาก Repeater (กดแก้ไข / ลบ) =====
    protected void rptProducts_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        int amuletId = Convert.ToInt32(e.CommandArgument);

        // ====== แก้ไข ======
        if (e.CommandName == "edit")
        {
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                string sql = "SELECT * FROM Amulet WHERE amuletid=@id";
                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@id", amuletId);

                conn.Open();
                SqlDataReader dr = cmd.ExecuteReader();

                if (dr.Read())
                {
                    hfEditID.Value = amuletId.ToString();
                    txtName.Text = dr["name"].ToString();
                    txtPrice.Text = dr["price"].ToString();
                    txtStock.Text = dr["StockQuantity"].ToString();
                    ddlCategory.SelectedValue = dr["categoryid"].ToString();
                    txtDesc.Text = dr["description"].ToString();
                }
            }

            // เปิด Modal
            ClientScript.RegisterStartupScript(
                this.GetType(),
                "openModal",
                "openModal();",
                true
            );
        }

        // ====== ลบ ======
        if (e.CommandName == "delete")
        {
            string imagePath = "";

            using (SqlConnection conn = new SqlConnection(connStr))
            {
                conn.Open();

                string getImgSql = "SELECT image FROM Amulet WHERE amuletid = @id";
                SqlCommand getCmd = new SqlCommand(getImgSql, conn);
                getCmd.Parameters.AddWithValue("@id", amuletId);

                object result = getCmd.ExecuteScalar();
                if (result != null)
                    imagePath = result.ToString();

                string delSql = "DELETE FROM Amulet WHERE amuletid = @id";
                SqlCommand delCmd = new SqlCommand(delSql, conn);
                delCmd.Parameters.AddWithValue("@id", amuletId);
                delCmd.ExecuteNonQuery();
            }

            // ลบไฟล์รูปออกจาก Server
            if (!string.IsNullOrEmpty(imagePath))
            {
                string fullPath = Server.MapPath(imagePath);
                if (File.Exists(fullPath))
                    File.Delete(fullPath);
            }

            LoadProducts(); // โหลดข้อมูลใหม่ (ยังอยู่หน้าเดิม)

            ClientScript.RegisterStartupScript(
                this.GetType(),
                "alert",
                "alert('ลบสินค้าเรียบร้อยแล้ว');",
                true
            );
        }
    }
}