<%@ Page Language="C#" AutoEventWireup="true" CodeFile="ForgotPassword.aspx.cs" Inherits="Account_ForgotPassword" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>รีเซ็ตรหัสผ่าน | เรือนพระเครื่อง</title>
    <link href="https://fonts.googleapis.com/css2?family=Kanit:wght@300;400;600&family=Charm:wght@600&display=swap" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=Chonburi&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>
    <link href="/CSS/ForgotPassword.css" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">
        <div class="forgot-wrapper">
            <div class="forgot-card">
                
                <div class="forgot-left">
                    <h1 class="forgot-title">ลืมรหัสผ่าน?</h1>

                    <asp:Panel ID="pnlVerify" runat="server">
                        <p class="forgot-sub">ยืนยันตัวตนเพื่อตั้งค่ารหัสผ่านใหม่</p>
                        
                        <div class="input-group">
                            <span class="icon"><i class="fa fa-user"></i></span>
                            <asp:TextBox ID="txtCheckUser" runat="server" CssClass="forgot-input" Placeholder="Username (ชื่อผู้ใช้)"></asp:TextBox>
                        </div>
                        <div class="input-group">
                            <span class="icon"><i class="fa fa-envelope"></i></span>
                            <asp:TextBox ID="txtCheckEmail" runat="server" CssClass="forgot-input" Placeholder="Email ที่ลงทะเบียนไว้"></asp:TextBox>
                        </div>

                        <asp:Button ID="btnVerify" runat="server" CssClass="forgot-btn" Text="ตรวจสอบข้อมูล" OnClick="btnVerify_Click" />
                    </asp:Panel>

                    <asp:Panel ID="pnlReset" runat="server" Visible="false">
                        <p class="forgot-sub" style="color:#2e7d32;">ข้อมูลถูกต้อง! ตั้งรหัสผ่านใหม่ได้เลย</p>

                        <div class="input-group">
                            <span class="icon"><i class="fa fa-lock"></i></span>
                            <asp:TextBox ID="txtNewPass" runat="server" CssClass="forgot-input" TextMode="Password" Placeholder="รหัสผ่านใหม่"></asp:TextBox>
                        </div>
                        <div class="input-group">
                            <span class="icon"><i class="fa fa-lock"></i></span>
                            <asp:TextBox ID="txtConfirmPass" runat="server" CssClass="forgot-input" TextMode="Password" Placeholder="ยืนยันรหัสผ่านใหม่"></asp:TextBox>
                        </div>

                        <asp:Button ID="btnSave" runat="server" CssClass="forgot-btn" Text="บันทึกรหัสผ่านใหม่" OnClick="btnSave_Click" />
                    </asp:Panel>

                    <asp:Label ID="lblMessage" runat="server" ForeColor="Red" style="display:block; margin-top:15px; text-align:center; font-weight:bold;"></asp:Label>

                    <p class="back-text">
                        <a href="Login.aspx"><i class="fas fa-arrow-left"></i> กลับไปเข้าสู่ระบบ</a>
                    </p>
                </div>

                <div class="forgot-right">
                    <div class="bg-image"></div>
                    <div class="forgot-overlay"></div>
                </div>

            </div>
        </div>
    </form>
</body>
</html>