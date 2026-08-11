using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

public partial class MyOrder : System.Web.UI.Page
{
    // ใช้ Connection String เดิมของคุณ
    string connStr = ConfigurationManager.ConnectionStrings["PhaCs68ConnectionString"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            if (Session["UserID"] == null)
            {
                // ตรวจสอบ path ของหน้า Login ให้ถูกต้อง
                Response.Redirect("~/Account/Login.aspx");
                return;
            }
            LoadMyOrders();
        }
    }

    private void LoadMyOrders()
    {
        // แปลง UserID เป็น int ตามโครงสร้างเดิม
        int userId = Convert.ToInt32(Session["UserID"]);

        // SQL 
        string sql = @"
            SELECT 
                O.orderid, 
                O.orderdate, 
                O.totalprice, 
                O.orderstatus,
                
                -- ดึงชื่อสินค้าชิ้นแรก
                (SELECT TOP 1 A.name 
                 FROM OrderDetail OD 
                 JOIN Amulet A ON OD.amuletid = A.amuletid 
                 WHERE OD.orderid = O.orderid) AS FirstItemName,

                -- ดึงข้อมูลที่อยู่ (จากตาราง ShippingAddress)
                ISNULL(S.receivename, '-') AS ShipName,
                ISNULL(S.phone, '-') AS ShipPhone,
                ISNULL(S.district, '-') AS ShipDistrict,
                ISNULL(S.province, '-') AS ShipProvince,
                ISNULL(S.postalcode, '-') AS ShipZip
                
            FROM [Order] O  
            LEFT JOIN ShippingAddress S ON O.Address = S.addressid 
            WHERE O.userid = @userid
            ORDER BY O.orderdate DESC";

        try
        {
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@userid", userId);
                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    if (dt.Rows.Count > 0)
                    {
                        rptOrders.DataSource = dt;
                        rptOrders.DataBind();
                        pnlNoOrders.Visible = false;
                    }
                    else
                    {
                        rptOrders.DataSource = null;
                        rptOrders.DataBind();
                        pnlNoOrders.Visible = true;
                    }
                }
            }
        }
        catch (Exception ex)
        {
            lblMessage.Text = "Error: " + ex.Message;
            lblMessage.Visible = true;
        }
    }

    // ==========================================================
    // ⭐ ส่วนที่แก้ไข 1: ปรับระดับสถานะเป็น 4 ระดับ ⭐
    // ==========================================================
    protected string GetTimelineClass(object statusObj, int stepIndex)
    {
        if (statusObj == null) return "";
        string status = statusObj.ToString();
        int currentLevel = 0;

        // ปรับ Status ให้ตรงกับ 4 ขั้นตอน
        switch (status)
        {
            case "New":
            case "Pending":
            case "Waiting Verify":
                currentLevel = 1; // ขั้นที่ 1: สั่งซื้อสำเร็จ
                break;

            case "Paid":
                currentLevel = 2; // ขั้นที่ 2: ชำระเงินแล้ว
                break;

            case "Preparing":
                currentLevel = 3; // ขั้นที่ 3: กำลังจัดเตรียม
                break;

            case "Shipped":
            case "Completed":
            case "Delivered":
                currentLevel = 4; // ขั้นที่ 4: จัดส่งแล้ว
                break;

            default:
                currentLevel = 1; // default ให้เริ่มต้นที่ 1
                break;
        }

        // ถ้าวงกลมนี้ (stepIndex) น้อยกว่าหรือเท่ากับสถานะปัจจุบัน -> ให้เป็นสีเขียว (active)
        if (stepIndex <= currentLevel) return "active";
        return "";
    }

    // ==========================================================
    // ⭐ ส่วนที่แก้ไข 2: ปรับความยาวหลอดสีเขียว (33%, 66%, 100%) ⭐
    // ==========================================================
    protected string GetProgressWidth(object statusObj)
    {
        if (statusObj == null) return "0%";
        string status = statusObj.ToString();

        switch (status)
        {
            case "New":
            case "Pending":
            case "Waiting Verify":
                return "13%";

            case "Paid":
                // เดิม 33% -> เปลี่ยนเป็น 35% (เพื่อให้เส้นวิ่งเลยจุดกึ่งกลางวงกลมที่ 2 แล้วให้วงกลมบัง)
                return "37%";

            case "Preparing":
                // เดิม 66% -> เปลี่ยนเป็น 70% (เพื่อให้เส้นวิ่งเลยจุดกึ่งกลางวงกลมที่ 3)
                return "63%";

            case "Shipped":
            case "Completed":
            case "Delivered":
                return "100%";

            default:
                return "0%";
        }
    }

    // ==========================================================
    // ⭐ ฟังก์ชันสำหรับแปลงสถานะเป็นภาษาไทย ⭐
    // ==========================================================
    protected string GetThaiStatus(object statusObj)
    {
        if (statusObj == null) return "";
        string status = statusObj.ToString().Trim(); // ตัดช่องว่างหน้าหลังออก

        // ใช้ ToUpper() เพื่อให้เช็คตัวพิมพ์เล็ก/ใหญ่ได้หมด
        switch (status.ToUpper())
        {
            case "CANCELLED":
            case "CANCEL":
                // ส่งคืนคำว่า "ยกเลิก" พร้อมสีแดง
                return "<span style='color:red; font-weight:bold;'>ยกเลิกแล้ว</span>";

            case "NEW":
            case "PENDING":
                return "<span style='color:orange;'>รอชำระเงิน</span>";

            case "PAID":
                return "<span style='color:blue;'>ชำระเงินแล้ว</span>";

            case "PREPARING":
                return "<span style='color:#17a2b8;'>กำลังเตรียมของ</span>";

            case "SHIPPED":
            case "DELIVERED":
            case "COMPLETED":
                return "<span style='color:green;'>จัดส่งสำเร็จ</span>";

            default:
                // ถ้าไม่ตรงเงื่อนไขข้างบน ให้แสดงค่าเดิมภาษาอังกฤษ
                return status;
        }
    }

    // ==========================================================
    // ⭐ ส่วนรีวิว (คงเดิมตามที่คุณมี) ⭐
    // ==========================================================
    protected void btnSubmitReview_Click(object sender, EventArgs e)
    {
        // 1. ตรวจสอบ Session
        if (Session["UserID"] == null)
        {
            Response.Redirect("~/Account/Login.aspx");
            return;
        }

        // 2. รับค่าและแปลงข้อมูล
        int userId = Convert.ToInt32(Session["UserID"]);

        int orderId = 0;
        bool isOrderValid = int.TryParse(hfReviewOrderId.Value, out orderId);

        int rating = 0;
        bool isRatingValid = int.TryParse(hfReviewScore.Value, out rating);

        string comment = txtReviewComment.Text.Trim();

        // ตรวจสอบความถูกต้อง
        if (!isOrderValid || !isRatingValid || orderId <= 0 || rating < 1 || rating > 5)
        {
            ClientScript.RegisterStartupScript(this.GetType(), "alert", "alert('ข้อมูลไม่ถูกต้อง กรุณาลองใหม่');", true);
            return;
        }

        try
        {
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                conn.Open();

                // (Check) เช็คว่าเคยรีวิวไปหรือยัง?
                string checkSql = "SELECT COUNT(*) FROM Review WHERE OrderID = @OrderID";
                SqlCommand checkCmd = new SqlCommand(checkSql, conn);
                checkCmd.Parameters.AddWithValue("@OrderID", orderId);
                int exists = (int)checkCmd.ExecuteScalar();

                if (exists > 0)
                {
                    ClientScript.RegisterStartupScript(this.GetType(), "alert", "alert('คุณได้รีวิวสินค้ารายการนี้ไปแล้ว'); window.location.href='MyOrder.aspx';", true);
                    return;
                }

                // 3. บันทึกลงตาราง Review
                string sql = @"INSERT INTO Review (OrderID, UserID, Rating, Comment, ReviewDate) 
                               VALUES (@OrderID, @UserID, @Rating, @Comment, GETDATE())";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@OrderID", orderId);
                cmd.Parameters.AddWithValue("@UserID", userId);
                cmd.Parameters.AddWithValue("@Rating", rating);

                if (string.IsNullOrEmpty(comment))
                    cmd.Parameters.AddWithValue("@Comment", DBNull.Value);
                else
                    cmd.Parameters.AddWithValue("@Comment", comment);

                cmd.ExecuteNonQuery();
            }

            // 4. แจ้งเตือนสำเร็จ
            string script = "alert('ขอบคุณสำหรับการรีวิว! ⭐'); window.location.href='MyOrder.aspx';";
            ClientScript.RegisterStartupScript(this.GetType(), "success", script, true);
        }
        catch (Exception ex)
        {
            string errorMsg = "เกิดข้อผิดพลาด: " + ex.Message.Replace("'", "");
            ClientScript.RegisterStartupScript(this.GetType(), "error", $"alert('{errorMsg}');", true);
            
        }
    }
}