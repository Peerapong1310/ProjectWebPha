using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.Security;
public partial class Account_Logout : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        // ล้าง Session
        Session.Clear();
        Session.Abandon();

        // ล้าง Auth Cookie
        FormsAuthentication.SignOut();
    }
}