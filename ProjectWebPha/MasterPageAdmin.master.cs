using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls; // จำเป็นต้องมีบรรทัดนี้เพื่อใช้ Label, Panel, LinkButton
using System.Web.Security;       // จำเป็นต้องมีบรรทัดนี้เพื่อใช้ FormsAuthentication

public partial class MasterPageAdmin : System.Web.UI.MasterPage
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            // 1. ตรวจสอบความปลอดภัย: ถ้าไม่ใช่ Admin ให้ดีดออกทันที
            if (Session["Role"] == null || Session["Role"].ToString() != "admin")
            {
                Response.Redirect("~/Account/Login.aspx");
            }
            else
            {
                // 2. ถ้าเป็น Admin แล้ว ให้แสดงชื่อบนแถบเมนู
                UpdateUserInterface();
            }
        }
    }

    // ฟังก์ชันจัดการแสดงผลชื่อ User
    private void UpdateUserInterface()
    {
        if (Session["Username"] != null)
        {
            // แสดง Panel ของผู้ใช้
            pnlUser.Visible = true;
            pnlGuest.Visible = false;

            // ดึงชื่อจาก Session มาแสดงใน Label
            lblUsername.Text = Session["Username"].ToString();
        }
    }

    // ฟังก์ชันเมื่อกดปุ่ม Logout
    protected void btnLogout_Click(object sender, EventArgs e)
    {
        // 1. ล้างข้อมูลใน Session
        Session.Clear();
        Session.Abandon();
        FormsAuthentication.SignOut();

        // 2. ล้าง Cookie Session (เพื่อความปลอดภัยสูงสุด)
        if (Request.Cookies["ASP.NET_SessionId"] != null)
        {
            Response.Cookies["ASP.NET_SessionId"].Value = string.Empty;
            Response.Cookies["ASP.NET_SessionId"].Expires = DateTime.Now.AddMonths(-20);
        }

        // 3. ส่งไปหน้า Logout (หน้าถอยหลังสวยๆ)
        // ** ตรวจสอบ path ให้ตรงกับตำแหน่งไฟล์ Logout.aspx  **
        Response.Redirect("~/Account/Logout.aspx");
    }
}