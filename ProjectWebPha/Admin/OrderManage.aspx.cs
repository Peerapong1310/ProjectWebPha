using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;             // เพิ่ม Using นี้
using System.Web.UI.WebControls;

public partial class Admin_OrderManage : System.Web.UI.Page
{
    // Connection String
    string connStr = ConfigurationManager.ConnectionStrings["PhaCs68ConnectionString"].ConnectionString; 

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            BindOrders();
        }
    }

    // --- 1. ฟังก์ชันดึงข้อมูล Order ลงตารางหลัก ---
    private void BindOrders()
    {
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            // JOIN ตาราง Order, Users และ Payment (เพื่อดูวิธีจ่ายเงิน)
            string query = @"
                SELECT O.orderid, O.orderdate, O.totalprice, O.orderstatus, O.userid, 
                       ISNULL(U.username, 'Unknown User') as username,
                       ISNULL(P.paymentmethod, O.PaymentMethod) as PaymentMethod
                FROM [Order] O
                LEFT JOIN [Users] U ON O.userid = U.userid
                LEFT JOIN [Payment] P ON O.orderid = P.orderid
                WHERE 1=1 ";

            if (ddlFilter.SelectedValue != "All")
            {
                query += " AND O.orderstatus = @status";
            }

            query += " ORDER BY O.orderdate DESC";

            SqlCommand cmd = new SqlCommand(query, conn);
            if (ddlFilter.SelectedValue != "All")
            {
                cmd.Parameters.AddWithValue("@status", ddlFilter.SelectedValue);
            }

            SqlDataAdapter da = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            da.Fill(dt);

            rptOrders.DataSource = dt;
            rptOrders.DataBind();

            lblNoData.Visible = (dt.Rows.Count == 0);
        }
    }

    // --- 2. ฟังก์ชันแปลสถานะเป็นภาษาไทย ---
    public string GetThaiStatus(object statusObj)
    {
        if (statusObj == null) return "";
        string status = statusObj.ToString();

        switch (status)
        {
            case "New": return "คำสั่งซื้อใหม่";
            case "Waiting Verify": return "รอตรวจสอบยอด";
            case "Paid": return "ชำระเงินแล้ว";
            case "Preparing": return "กำลังเตรียมสินค้า";
            case "Shipped": return "จัดส่งแล้ว";
            case "Completed": return "สำเร็จ";
            case "Cancelled": return "ยกเลิก";
            default: return status;
        }
    }

    protected void ddlFilter_SelectedIndexChanged(object sender, EventArgs e)
    {
        BindOrders();
        updGrid.Update();
    }

    // กดปุ่มดูรายละเอียด (รูปแว่นขยาย/ลูกศร)
    protected void rptOrders_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "ViewDetail")
        {
            string id = e.CommandArgument.ToString();
            ShowModal(id);
        }
    }

    // --- 3. ฟังก์ชันแสดง Modal (ดึงสลิป + ที่อยู่ + สินค้า) ---
    private void ShowModal(string orderId)
    {
        // ตั้งค่าเริ่มต้นเพื่อป้องกันค่าว่าง
        lblModalOrderID.Text = orderId;
        lblCustomerName.Text = "-";
        lblAddress.Text = "-";
        lblPhone.Text = "-";
        lblPayMethod.Text = "-";
        lblTotal.Text = "0 บาท";
        pnlSlip.Visible = false;

        using (SqlConnection conn = new SqlConnection(connStr))
        {
            conn.Open();

            // 1. ดึงข้อมูล Header
            string sqlHead = @"
            SELECT O.orderid, O.orderstatus, O.totalprice,
                   ISNULL(S.receivename, U.username) AS CustomerName, 
                   S.phone, 
                   ISNULL(S.district, '') + ' ' + ISNULL(S.province, '') + ' ' + ISNULL(S.postalcode, '') AS FullAddr,
                   ISNULL(P.paymentmethod, O.PaymentMethod) as PaymentMethod,
                   P.SlipImage 
            FROM [Order] O
            LEFT JOIN [Users] U ON O.userid = U.userid
            LEFT JOIN [ShippingAddress] S ON O.Address = S.addressid
            LEFT JOIN [Payment] P ON O.orderid = P.orderid
            WHERE O.orderid = @id";

            SqlCommand cmd = new SqlCommand(sqlHead, conn);
            cmd.Parameters.AddWithValue("@id", orderId);

            try
            {
                SqlDataReader dr = cmd.ExecuteReader();

                if (dr.Read())
                {
                    lblModalOrderID.Text = dr["orderid"].ToString();
                    lblCustomerName.Text = dr["CustomerName"].ToString();
                    lblAddress.Text = dr["FullAddr"].ToString();
                    lblPhone.Text = dr["phone"] != DBNull.Value ? dr["phone"].ToString() : "-";
                    lblPayMethod.Text = dr["PaymentMethod"] != DBNull.Value ? dr["PaymentMethod"].ToString() : "-";
                    lblTotal.Text = Convert.ToDecimal(dr["totalprice"]).ToString("N0") + " บาท";

                    string st = dr["orderstatus"].ToString();
                    lblCurrentStatus.Text = GetThaiStatus(st);

                    if (!string.IsNullOrEmpty(st) && ddlUpdateStatus.Items.FindByValue(st) != null)
                    {
                        ddlUpdateStatus.SelectedValue = st;
                    }

                    // ดึงรูปสลิป
                    string slipPath = "";
                    if (dr["SlipImage"] != DBNull.Value) slipPath = dr["SlipImage"].ToString();

                    if (!string.IsNullOrEmpty(slipPath))
                    {
                        pnlSlip.Visible = true;
                        imgSlip.ImageUrl = ResolveUrl(slipPath);
                        linkFullSlip.HRef = ResolveUrl(slipPath);
                    }
                }
                dr.Close();
            }
            catch (Exception ex)
            {
                lblCustomerName.Text = "Error: " + ex.Message;
            }

            // 2. ดึงรายการสินค้า
            try
            {
                string sqlItems = @"
                SELECT d.quantity, d.unitprice, a.name, a.image 
                FROM [OrderDetail] d
                LEFT JOIN [Amulet] a ON d.amuletid = a.amuletid
                WHERE d.orderid = @id";

                SqlCommand cmdItem = new SqlCommand(sqlItems, conn);
                cmdItem.Parameters.AddWithValue("@id", orderId);

                SqlDataAdapter da = new SqlDataAdapter(cmdItem);
                DataTable dt = new DataTable();
                da.Fill(dt);

                rptItems.DataSource = dt;
                rptItems.DataBind();
            }
            catch { /* เงียบไว้ถ้าโหลดสินค้าไม่ได้ */ }
        }

        // เปิด Modal
        pnlModal.Visible = true;
        updModal.Update();
    }

    protected void btnClose_Click(object sender, EventArgs e)
    {
        pnlModal.Visible = false;
        updModal.Update();
    }

    // --- 4. บันทึกเปลี่ยนสถานะ ---
    protected void btnSave_Click(object sender, EventArgs e)
    {
        string newStatus = ddlUpdateStatus.SelectedValue;
        string oid = lblModalOrderID.Text;

        using (SqlConnection conn = new SqlConnection(connStr))
        {
            conn.Open();

            // อัปเดตตาราง Order
            string sql = "UPDATE [Order] SET orderstatus = @st WHERE orderid = @id";
            SqlCommand cmd = new SqlCommand(sql, conn);
            cmd.Parameters.AddWithValue("@st", newStatus);
            cmd.Parameters.AddWithValue("@id", oid);
            cmd.ExecuteNonQuery();

            // (เสริม) ถ้า Admin กด "Paid" ให้อัปเดตตาราง Payment ด้วย
            if (newStatus == "Paid")
            {
                string sqlPay = "UPDATE Payment SET paymentstatus = 'Paid' WHERE orderid = @id";
                SqlCommand cmdPay = new SqlCommand(sqlPay, conn);
                cmdPay.Parameters.AddWithValue("@id", oid);
                cmdPay.ExecuteNonQuery();
            }
        }

        pnlModal.Visible = false;
        BindOrders(); // โหลดตารางใหม่
        updModal.Update();
        updGrid.Update();
    }

    // ==========================================================
    // ⭐ ส่วนที่เพิ่มใหม่: ฟังก์ชันสำหรับปุ่ม Reset All ⭐
    // ==========================================================
    /*protected void btnResetAll_Click(object sender, EventArgs e)
    {
        // SQL ชุดใหญ่: ลบลูก -> ลบแม่ -> ลบที่อยู่ -> รีเซตเลข Running
        string sql = @"
            -- 1. ลบข้อมูลในตารางลูก (ที่อ้างอิง OrderID)
            DELETE FROM Review;
            DELETE FROM OrderDetail;
            DELETE FROM Payment;

            -- 2. ลบข้อมูลตารางหลัก (Order)
            DELETE FROM [Order];

            -- 3. ลบข้อมูลตารางที่อยู่ (ShippingAddress)
            -- (ต้องลบ Order ก่อนถึงจะลบตัวนี้ได้ เพราะ Order อ้างอิง AddressID)
            DELETE FROM ShippingAddress;

            -- 4. รีเซตเลข ID ให้เริ่มนับ 1 ใหม่
            DBCC CHECKIDENT ('Review', RESEED, 0);
            DBCC CHECKIDENT ('OrderDetail', RESEED, 0);
            DBCC CHECKIDENT ('Payment', RESEED, 0);
            DBCC CHECKIDENT ('[Order]', RESEED, 0);
            DBCC CHECKIDENT ('ShippingAddress', RESEED, 0);
        ";

        try
        {
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                conn.Open();
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.ExecuteNonQuery();
                }
            }

            // รีเฟรชหน้าจอหลังจากลบ
            BindOrders();
            updGrid.Update();

            // แจ้งเตือนสำเร็จ
            ScriptManager.RegisterStartupScript(this, this.GetType(), "alert",
                "alert('✅ ล้างข้อมูลทั้งหมดเรียบร้อยแล้ว!\\nระบบพร้อมสำหรับการสั่งซื้อใหม่เริ่มที่ #1');", true);
        }
        catch (Exception ex)
        {
            // แจ้งเตือนถ้ามี Error
            string msg = "เกิดข้อผิดพลาด: " + ex.Message.Replace("'", "").Replace("\n", "");
            ScriptManager.RegisterStartupScript(this, this.GetType(), "alert",
                $"alert('{msg}');", true);
        }
    }*/
}