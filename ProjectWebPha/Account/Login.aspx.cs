using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.Security;

public partial class Account_Login : System.Web.UI.Page
{
    protected void btnLogin_Click(object sender, EventArgs e)
    {
        string username = txtUsername.Text.Trim();
        string password = txtPassword.Text.Trim();

        string connStr = ConfigurationManager.ConnectionStrings["PhaCs68ConnectionString"].ConnectionString;

        using (SqlConnection conn = new SqlConnection(connStr))
        {
            string query = @"
                SELECT u.userid, u.username, r.rolename
                FROM Users u
                INNER JOIN Roles r ON u.roleid = r.roleid
                WHERE u.username = @username AND u.password = @password
            ";

            SqlCommand cmd = new SqlCommand(query, conn);
            cmd.Parameters.AddWithValue("@username", username);
            cmd.Parameters.AddWithValue("@password", password);

            conn.Open();
            SqlDataReader reader = cmd.ExecuteReader();

            if (reader.Read())
            {
                // เก็บ Session
                Session["UserID"] = reader["userid"].ToString();
                Session["Username"] = reader["username"].ToString();
                Session["Role"] = reader["rolename"].ToString();

                string role = reader["rolename"].ToString();

                // ⭐ บอก ASP.NET ว่าผู้ใช้ล็อกอินแล้ว
                FormsAuthentication.SetAuthCookie(username, false);

                // Redirect ตามสิทธิ์
                if (role == "admin")
                {
                    Response.Redirect(ResolveUrl("~/Admin/AddProduct.aspx"));
                }
                else
                {
                    Response.Redirect(ResolveUrl("~/index.aspx"));
                }
            }
            else
            {
                ClientScript.RegisterStartupScript(
                    this.GetType(),
                    "alert",
                    "alert('ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง');",
                    true
                );
            }
        }
    }
}
