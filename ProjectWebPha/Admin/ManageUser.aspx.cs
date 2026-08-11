using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class Admin_ManageUser : System.Web.UI.Page
{
    // ใช้ Connection String 
    string connStr = ConfigurationManager.ConnectionStrings["PhaCs68ConnectionString"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            BindGrid();
            LoadStats();
        }
    }

    // ฟังก์ชันดึงข้อมูลมาแสดงในตาราง
    private void BindGrid()
    {
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            // ระบุชื่อคอลัมน์ให้ครบ รวมถึง CreateDate
            string sql = "SELECT userid, username, email, roleid, CreateDate FROM Users";

            // ถ้ามีการค้นหา ให้เพิ่ม WHERE
            if (!string.IsNullOrEmpty(txtSearch.Text))
            {
                sql += " WHERE username LIKE @Search OR email LIKE @Search";
            }

            SqlCommand cmd = new SqlCommand(sql, conn);

            if (!string.IsNullOrEmpty(txtSearch.Text))
            {
                cmd.Parameters.AddWithValue("@Search", "%" + txtSearch.Text.Trim() + "%");
            }

            SqlDataAdapter da = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            da.Fill(dt);

            gvUsers.DataSource = dt;
            gvUsers.DataBind();
        }
    }

    // ฟังก์ชันนับจำนวนคนแสดงใน Card ด้านบน
    private void LoadStats()
    {
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            conn.Open();

            // นับ User ทั้งหมด
            SqlCommand cmdTotal = new SqlCommand("SELECT COUNT(*) FROM Users", conn);
            int total = (int)cmdTotal.ExecuteScalar();
            lblTotalUsers.Text = total.ToString();

            // นับ Admin (สมมติ RoleID 1 = Admin)
            SqlCommand cmdAdmin = new SqlCommand("SELECT COUNT(*) FROM Users WHERE roleid = 1", conn);
            int admins = (int)cmdAdmin.ExecuteScalar();
            lblTotalAdmins.Text = admins.ToString();
        }
    }

    // เมื่อพิมพ์ในช่องค้นหา (AutoPostBack = true)
    protected void txtSearch_TextChanged(object sender, EventArgs e)
    {
        BindGrid();
    }

    // 1. กดปุ่ม Edit (รูปดินสอ)
    protected void gvUsers_RowEditing(object sender, GridViewEditEventArgs e)
    {
        gvUsers.EditIndex = e.NewEditIndex;
        BindGrid();

        // ตั้งค่า DropDownList ให้ตรงกับ Role ปัจจุบัน
        GridViewRow row = gvUsers.Rows[e.NewEditIndex];
        // (เนื่องจากเราต้อง bind ใหม่ การหา control ทันทีอาจจะยากใน webforms 
        // ปกติเราจะปล่อยให้ user เลือกใหม่ หรือต้องเขียนโค้ดซับซ้อนเพื่อ pre-select
        // ในที่นี้เพื่อให้โค้ดง่าย User ต้องเลือก Role ใหม่เองถ้าจะแก้)
    }

    // 2. กดปุ่ม ยกเลิก
    protected void gvUsers_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e)
    {
        gvUsers.EditIndex = -1;
        BindGrid();
    }

    // 3. กดปุ่ม บันทึก (Update)
    protected void gvUsers_RowUpdating(object sender, GridViewUpdateEventArgs e)
    {
        // รับค่า ID ของแถวที่แก้
        int userId = Convert.ToInt32(gvUsers.DataKeys[e.RowIndex].Value);

        // หา TextBox และ DropDown ในแถวนั้น
        TextBox txtName = (TextBox)gvUsers.Rows[e.RowIndex].FindControl("txtEditUsername");
        TextBox txtEmail = (TextBox)gvUsers.Rows[e.RowIndex].FindControl("txtEditEmail");
        DropDownList ddlRole = (DropDownList)gvUsers.Rows[e.RowIndex].FindControl("ddlRole");

        // อัปเดตลง Database
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            string sql = "UPDATE Users SET username=@User, email=@Mail, roleid=@Role WHERE userid=@ID";
            SqlCommand cmd = new SqlCommand(sql, conn);
            cmd.Parameters.AddWithValue("@User", txtName.Text);
            cmd.Parameters.AddWithValue("@Mail", txtEmail.Text);
            cmd.Parameters.AddWithValue("@Role", ddlRole.SelectedValue);
            cmd.Parameters.AddWithValue("@ID", userId);

            conn.Open();
            cmd.ExecuteNonQuery();
        }

        // รีเซ็ต GridView
        gvUsers.EditIndex = -1;
        BindGrid();
        LoadStats(); // อัปเดตตัวเลขด้วย
    }

    // 4. กดปุ่ม ลบ (Delete)
    protected void gvUsers_RowDeleting(object sender, GridViewDeleteEventArgs e)
    {
        int userId = Convert.ToInt32(gvUsers.DataKeys[e.RowIndex].Value);

        using (SqlConnection conn = new SqlConnection(connStr))
        {
            string sql = "DELETE FROM Users WHERE userid=@ID";
            SqlCommand cmd = new SqlCommand(sql, conn);
            cmd.Parameters.AddWithValue("@ID", userId);

            conn.Open();
            cmd.ExecuteNonQuery();
        }

        BindGrid();
        LoadStats();
    }
}