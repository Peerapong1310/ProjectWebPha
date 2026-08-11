using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Drawing; // สำหรับเปลี่ยนสีตัวหนังสือ

public partial class Account_ForgotPassword : System.Web.UI.Page
{
    string connStr = ConfigurationManager.ConnectionStrings["PhaCs68ConnectionString"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {

    }

    // กดปุ่มตรวจสอบ
    protected void btnVerify_Click(object sender, EventArgs e)
    {
        string username = txtCheckUser.Text.Trim();
        string email = txtCheckEmail.Text.Trim();

        if (username == "" || email == "")
        {
            ShowMsg("กรุณากรอกข้อมูลให้ครบถ้วน", false);
            return;
        }

        // เช็คว่ามี User คู่กับ Email นี้จริงไหม
        string sql = "SELECT COUNT(*) FROM Users WHERE Username = @User AND Email = @Email";

        using (SqlConnection conn = new SqlConnection(connStr))
        {
            SqlCommand cmd = new SqlCommand(sql, conn);
            cmd.Parameters.AddWithValue("@User", username);
            cmd.Parameters.AddWithValue("@Email", email);

            try
            {
                conn.Open();
                int count = (int)cmd.ExecuteScalar();

                if (count > 0)
                {
                    // เจอข้อมูลถูกต้อง!
                    pnlVerify.Visible = false; // ซ่อนส่วนตรวจสอบ
                    pnlReset.Visible = true;   // แสดงส่วนแก้รหัส

                    // เก็บ Username ไว้ในตัวแปรชั่วคราว (ViewState) เพื่อเอาไปใช้ตอนกดบันทึก
                    ViewState["ResetUser"] = username;
                    ShowMsg("", true); // เคลียร์ข้อความ
                }
                else
                {
                    ShowMsg("ไม่พบข้อมูล Username หรือ Email นี้ในระบบ", false);
                }
            }
            catch (Exception ex)
            {
                ShowMsg("Error: " + ex.Message, false);
            }
        }
    }

    // กดปุ่มบันทึกรหัสใหม่
    protected void btnSave_Click(object sender, EventArgs e)
    {
        string newPass = txtNewPass.Text;
        string confirmPass = txtConfirmPass.Text;
        string targetUser = ViewState["ResetUser"] as string; // ดึงชื่อ User ที่ผ่านการตรวจสอบมาแล้ว

        if (string.IsNullOrEmpty(newPass))
        {
            ShowMsg("กรุณาตั้งรหัสผ่านใหม่", false);
            return;
        }
        if (newPass != confirmPass)
        {
            ShowMsg("รหัสผ่านไม่ตรงกัน", false);
            return;
        }

        // อัปเดตรหัสผ่านลงฐานข้อมูล
        string sql = "UPDATE Users SET Password = @Pass WHERE Username = @User";

        using (SqlConnection conn = new SqlConnection(connStr))
        {
            SqlCommand cmd = new SqlCommand(sql, conn);
            cmd.Parameters.AddWithValue("@Pass", newPass); // ถ้ามีการเข้ารหัส Hash ให้ใส่ตรงนี้
            cmd.Parameters.AddWithValue("@User", targetUser);

            try
            {
                conn.Open();
                cmd.ExecuteNonQuery();

                // สำเร็จ
                ShowMsg("เปลี่ยนรหัสผ่านเรียบร้อยแล้ว!", true);
                pnlReset.Visible = false; // ซ่อนฟอร์ม

                // พาไปหน้า Login อัตโนมัติใน 2 วินาที (ใช้ JavaScript ช่วย)
                string script = "<script>setTimeout(function(){ window.location='Login.aspx'; }, 2000);</script>";
                ClientScript.RegisterStartupScript(this.GetType(), "Redirect", script);
            }
            catch (Exception ex)
            {
                ShowMsg("Error Update: " + ex.Message, false);
            }
        }
    }

    private void ShowMsg(string text, bool success)
    {
        lblMessage.Text = text;
        lblMessage.ForeColor = success ? Color.Green : Color.Red;
    }
}