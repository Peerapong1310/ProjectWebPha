using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.Security;

public partial class MasterPageA : System.Web.UI.MasterPage
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            // เรียกใช้ฟังก์ชันจัดการหน้าจอ (ที่เคยแดง ตอนนี้จะหายแดงแล้ว)
            UpdateUserInterface();
        }
    }

    // --- ส่วนที่ขาดหายไปคือก้อนนี้ครับ ---
    private void UpdateUserInterface()
    {
        // 1. เช็คว่ามี Username ใน Session ไหม (Login หรือยัง)
        if (Session["Username"] != null)
        {
            // --- กรณี Login แล้ว ---
            pnlGuest.Visible = false; // ซ่อนปุ่ม Login
            pnlUser.Visible = true;   // โชว์ชื่อ User + ปุ่ม Logout
            lblUsername.Text = Session["Username"].ToString();

            // 2. เช็คว่าเป็น Admin ไหม
            if (IsUserAdmin())
            {
                liAdmin.Visible = true; // ถ้าเป็น Admin ให้เห็นเมนูจัดการ
            }
            else
            {
                liAdmin.Visible = false; // ถ้าเป็น User ธรรมดา ซ่อนเมนูจัดการ
            }
        }
        else
        {
            // --- กรณีเป็น Guest (ยังไม่ Login) ---
            pnlGuest.Visible = true;  // โชว์ปุ่ม Login
            pnlUser.Visible = false;  // ซ่อนชื่อ User
            liAdmin.Visible = false;  // ซ่อนเมนู Admin
        }
    }

    // ฟังก์ชันช่วยเช็คว่าเป็น Admin หรือไม่
    private bool IsUserAdmin()
    {
        if (Session["Role"] != null &&
            Session["Role"].ToString().Equals("admin", StringComparison.OrdinalIgnoreCase))
        {
            return true;
        }
        return false;
    }
    // ----------------------------------

    protected void btnAdmin_Click(object sender, EventArgs e)
    {
        // ตรวจสอบซ้ำอีกรอบก่อนเปลี่ยนหน้า
        if (IsUserAdmin())
        {
            Response.Redirect("~/Admin/AddProduct.aspx");
        }
        else
        {
            // ถ้าไม่ใช่ Admin ดีดไปหน้า Login
            Response.Redirect("~/Account/Login.aspx");
        }
    }

    protected void btnLogout_Click(object sender, EventArgs e)
    {
        // 1. ล้าง Session และการระบุตัวตน (เหมือนเดิม)
        Session.Clear();
        Session.Abandon();
        FormsAuthentication.SignOut();

        // ล้าง Cookie Session (ถ้ามี)
        if (Request.Cookies["ASP.NET_SessionId"] != null)
        {
            Response.Cookies["ASP.NET_SessionId"].Value = string.Empty;
            Response.Cookies["ASP.NET_SessionId"].Expires = DateTime.Now.AddMonths(-20);
        }

        // 2. แก้ไขตรงนี้: เปลี่ยนจาก index.aspx เป็น path ของไฟล์ Logout.aspx
        // (สมมติว่าไฟล์ Logout.aspx อยู่ในโฟลเดอร์ Account)
        Response.Redirect("~/Account/Logout.aspx");
    }
}