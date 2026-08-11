using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.Script.Serialization;

public partial class Admin_AdminDashboard : System.Web.UI.Page
{
    // ตรวจสอบชื่อ Connection String ใน Web.config ว่าชื่อนี้ถูกต้องไหม
    string connStr = ConfigurationManager.ConnectionStrings["PhaCs68ConnectionString"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            // เรียกฟังก์ชันโหลดข้อมูล
            LoadSummaryCards();
            LoadRecentOrders();
            LoadChartData();
            LoadRecentReviews();
        }
    }

    // ==========================================
    // 1. ส่วนรีวิว (แบบแสดง Error ออกหน้าจอ)
    // ==========================================
    private void LoadRecentReviews()
    {
        // SQL Query แบบ LEFT JOIN (ครอบคลุมกรณีหา user ไม่เจอ)
        string sql = @"
            SELECT TOP 5 
                R.Rating, 
                R.Comment, 
                R.ReviewDate, 
                ISNULL(U.username, 'ไม่ระบุชื่อ') AS Username,
                ISNULL(O.orderid, 0) AS OrderID
            FROM Review R
            LEFT JOIN Users U ON R.UserID = U.userid
            LEFT JOIN [Order] O ON R.OrderID = O.orderid
            ORDER BY R.ReviewDate DESC";

        using (SqlConnection conn = new SqlConnection(connStr))
        {
            try
            {
                conn.Open(); // ลองเปิดการเชื่อมต่อ
                SqlDataAdapter da = new SqlDataAdapter(sql, conn);
                DataTable dt = new DataTable();
                da.Fill(dt);

                if (dt.Rows.Count > 0)
                {
                    rptRecentReviews.DataSource = dt;
                    rptRecentReviews.DataBind();
                    pnlNoReviews.Visible = false;
                }
                else
                {
                    // กรณีคิวรี่ผ่าน แต่ไม่มีข้อมูลในตาราง
                    pnlNoReviews.Visible = true;
                    Response.Write("<h3 style='color:blue; background:white;'>เชื่อมต่อได้ แต่ไม่พบข้อมูลในตาราง Reviews (Rows = 0)</h3>");
                }
            }
            catch (Exception ex)
            {
                // *** ถ้ามี Error จะโชว์ข้อความสีแดงที่ด้านบนของเว็บ ***
                pnlNoReviews.Visible = true;
                Response.Write("<div style='background-color: #ffdddd; border-left: 6px solid #f44336; padding: 20px; margin: 20px;'>");
                Response.Write("<h3 style='color:red;'>เกิดข้อผิดพลาด (Error):</h3>");
                Response.Write("<p><strong>Message:</strong> " + ex.Message + "</p>");
                Response.Write("</div>");
            }
        }
    }

    // 2. โหลดข้อมูลใส่ Card (ยอดขาย)
    private void LoadSummaryCards()
    {
        try
        {
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                conn.Open();

                // ยอดขายรวม
                string sqlTotal = "SELECT SUM(totalprice) FROM [Order] WHERE orderstatus != 'Cancelled'";
                SqlCommand cmdTotal = new SqlCommand(sqlTotal, conn);
                object resultTotal = cmdTotal.ExecuteScalar();
                lblTotalSales.Text = (resultTotal != DBNull.Value) ? string.Format("{0:N0}", resultTotal) : "0";

                // ยอดขายวันนี้
                string sqlToday = "SELECT SUM(totalprice) FROM [Order] WHERE CAST(orderdate AS DATE) = CAST(GETDATE() AS DATE) AND orderstatus != 'Cancelled'";
                SqlCommand cmdToday = new SqlCommand(sqlToday, conn);
                object resultToday = cmdToday.ExecuteScalar();
                lblTodaySales.Text = (resultToday != DBNull.Value) ? string.Format("{0:N0}", resultToday) : "0";

                // จำนวนคำสั่งซื้อ
                string sqlCount = "SELECT COUNT(*) FROM [Order]";
                SqlCommand cmdCount = new SqlCommand(sqlCount, conn);
                object resultCount = cmdCount.ExecuteScalar();
                lblTotalOrders.Text = (resultCount != null) ? resultCount.ToString() : "0";
            }
        }
        catch (Exception ex)
        {
            lblTotalSales.Text = "Err";
            // ไม่ต้องแจ้งเตือนตรงนี้ ให้ไปดู Error ที่ส่วนรีวิวแทน
        }
    }

    // 3. โหลดตารางออเดอร์ล่าสุด
    private void LoadRecentOrders()
    {
        string sql = @"
            SELECT TOP 10 
                O.orderid, 
                O.orderdate, 
                O.totalprice, 
                O.orderstatus,
                ISNULL(U.username, 'Unknown') AS CustomerName 
            FROM [Order] O
            LEFT JOIN Users U ON O.userid = U.userid
            ORDER BY O.orderdate DESC";

        using (SqlConnection conn = new SqlConnection(connStr))
        {
            try
            {
                SqlDataAdapter da = new SqlDataAdapter(sql, conn);
                DataTable dt = new DataTable();
                da.Fill(dt);
                gvRecentOrders.DataSource = dt;
                gvRecentOrders.DataBind();
            }
            catch { }
        }
    }

    // 4. กราฟ
    private void LoadChartData()
    {
        string sql = @"
            SELECT 
                FORMAT(orderdate, 'dd/MM') as DateLabel, 
                SUM(totalprice) as TotalSales
            FROM [Order]
            WHERE orderdate >= DATEADD(day, -7, GETDATE())
              AND orderstatus != 'Cancelled'
            GROUP BY FORMAT(orderdate, 'dd/MM'), CAST(orderdate AS DATE)
            ORDER BY CAST(orderdate AS DATE)";

        using (SqlConnection conn = new SqlConnection(connStr))
        {
            try
            {
                SqlCommand cmd = new SqlCommand(sql, conn);
                conn.Open();
                SqlDataReader dr = cmd.ExecuteReader();

                List<string> labels = new List<string>();
                List<decimal> data = new List<decimal>();

                while (dr.Read())
                {
                    labels.Add(dr["DateLabel"].ToString());
                    data.Add(Convert.ToDecimal(dr["TotalSales"]));
                }

                JavaScriptSerializer serializer = new JavaScriptSerializer();
                hfChartLabels.Value = serializer.Serialize(labels);
                hfChartData.Value = serializer.Serialize(data);
            }
            catch { }
        }
    }

    // Helper: สร้างดาว
    public string GenerateStarHtml(object ratingObj)
    {
        if (ratingObj == null || ratingObj == DBNull.Value) return "";
        int rating = 0;
        int.TryParse(ratingObj.ToString(), out rating);
        string html = "";
        for (int i = 0; i < rating; i++) html += "<i class='fas fa-star' style='color:#ffc107;'></i> ";
        for (int i = rating; i < 5; i++) html += "<i class='far fa-star' style='color:#ddd;'></i> ";
        return html;
    }
}