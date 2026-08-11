using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Security.Cryptography;
using System.Text;
using System.Web.UI;
using System.Text.RegularExpressions;

public partial class Account_Register : System.Web.UI.Page
{
    // ดึง Connection String จาก Web.config
    
    string connStr = ConfigurationManager.ConnectionStrings["PhaCs68ConnectionString"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {

    }

    protected void btnRegister_Click(object sender, EventArgs e)
    {
        // 1. รับค่าจากหน้าเว็บ
        string username = txtUsername.Text.Trim();
        string email = txtEmail.Text.Trim();
        string password = txtPassword.Text.Trim();
        string confirm = txtConfirm.Text.Trim();

        // 2. ตรวจสอบว่ากรอกครบไหม
        if (username == "" || email == "" || password == "")
        {
            ShowAlert("กรุณากรอกข้อมูลให้ครบถ้วน");
            return;
        }

        // ----------------------------------------------------------------------
        // ตรวจสอบรูปแบบ Email (ต้องมี @ และ . และตัวอักษรภาษาอังกฤษ)
        // ----------------------------------------------------------------------
        string emailPattern = @"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$";
        if (!Regex.IsMatch(email, emailPattern))
        {
            ShowAlert("รูปแบบอีเมลไม่ถูกต้อง (ตัวอย่าง: name@example.com)");
            return;
        }

        // ** ถ้าต้องการบังคับเฉพาะ Gmail ให้เปิดคอมเมนต์ด้านล่างนี้ใช้แทน **
        /*
        if (!email.EndsWith("@gmail.com"))
        {
            ShowAlert("กรุณาใช้อีเมล @gmail.com เท่านั้น");
            return;
        }
        */
        // ----------------------------------------------------------------------

        // 3. ตรวจสอบรหัสผ่านยืนยัน
        if (password != confirm)
        {
            ShowAlert("รหัสผ่านไม่ตรงกัน");
            return;
        }

        // 4. เช็คว่าชื่อหรืออีเมลซ้ำไหม
        if (CheckDuplicate(username, email))
        {
            ShowAlert("ชื่อผู้ใช้งานหรืออีเมลนี้ ถูกใช้งานแล้ว");
            return;
        }

        // 5. บันทึกลงฐานข้อมูล
        if (RegisterUser(username, email, password))
        {
            // สมัครสำเร็จ
            string script = "alert('สมัครสมาชิกสำเร็จ! กรุณาเข้าสู่ระบบ'); window.location='Login.aspx';";
            ScriptManager.RegisterStartupScript(this, this.GetType(), "Success", script, true);
        }
        else
        {
            ShowAlert("เกิดข้อผิดพลาดในการบันทึกข้อมูล กรุณาลองใหม่");
        }
    }

    // ฟังก์ชันเช็คค่าซ้ำ
    private bool CheckDuplicate(string user, string mail)
    {
        bool isDuplicate = false;
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            // ใช้ชื่อตาราง Users และคอลัมน์ username, email (ตามรูป)
            string sql = "SELECT COUNT(*) FROM Users WHERE username = @User OR email = @Mail";
            SqlCommand cmd = new SqlCommand(sql, conn);
            cmd.Parameters.AddWithValue("@User", user);
            cmd.Parameters.AddWithValue("@Mail", mail);

            try
            {
                conn.Open();
                int count = (int)cmd.ExecuteScalar();
                if (count > 0) isDuplicate = true;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("CheckDup Error: " + ex.Message);
            }
        }
        return isDuplicate;
    }

    // ฟังก์ชันบันทึกข้อมูล
    // ในไฟล์ Register.aspx.cs

    private bool RegisterUser(string user, string mail, string pass)
    {
        try
        {
         
            // กำหนด Role เริ่มต้น (สมมติ 2 = User)
            int defaultRoleId = 2;

            using (SqlConnection conn = new SqlConnection(connStr))
            {
                string sql = "INSERT INTO Users (username, password, email, roleid) VALUES (@User, @Pass, @Mail, @Role)";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@User", user);

                // แก้ตรงนี้: ส่งค่า pass (ตัวเลข 1234) เข้าไปตรงๆ
                cmd.Parameters.AddWithValue("@Pass", pass);

                cmd.Parameters.AddWithValue("@Mail", mail);
                cmd.Parameters.AddWithValue("@Role", defaultRoleId);

                conn.Open();
                cmd.ExecuteNonQuery();
            }
            return true;
        }
        catch (Exception ex)
        {
            System.Diagnostics.Debug.WriteLine("Register Error: " + ex.Message);
            return false;
        }
    }

    // ฟังก์ชันเข้ารหัส Password
    private string HashPassword(string password)
    {
        using (SHA256 sha256 = SHA256.Create())
        {
            byte[] bytes = sha256.ComputeHash(Encoding.UTF8.GetBytes(password));
            StringBuilder builder = new StringBuilder();
            for (int i = 0; i < bytes.Length; i++)
            {
                builder.Append(bytes[i].ToString("x2"));
            }
            return builder.ToString();
        }
    }

    // ฟังก์ชันแจ้งเตือน (Alert)
    private void ShowAlert(string message)
    {
        string script = $"alert('{message}');";
        ScriptManager.RegisterStartupScript(this, this.GetType(), "Alert", script, true);
    }
}