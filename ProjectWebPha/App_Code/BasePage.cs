using System;
using System.Web;
using System.Web.UI;

public class BasePage : Page
{
    protected override void OnPreInit(EventArgs e)
    {
        base.OnPreInit(e);

        string role = Session["Role"]?.ToString().ToLower();

        // ===== ถ้าเป็นหน้า Admin =====
        if (Request.Path.ToLower().Contains("/admin/"))
        {
            if (role != "admin")
            {
                Response.Redirect("~/Account/Login.aspx");
                return;
            }

            this.MasterPageFile = "~/MasterPageAdmin.master";
        }
        else
        {
            this.MasterPageFile = "~/MasterPageUser.master";
        }
    }
}
