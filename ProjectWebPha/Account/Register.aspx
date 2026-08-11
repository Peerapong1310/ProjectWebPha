<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Register.aspx.cs" Inherits="Account_Register" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>สมัครสมาชิก | เรือนพระเครื่อง</title>

    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Kanit:wght@300;400;600&family=Charm:wght@600&display=swap" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=Charm:wght@400;700&family=Kanit:wght@400;600;700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Thai+Sadith&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Chonburi&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Charm:wght@400;700&family=TH+Sarabun+New:wght@400;700&display=swap" rel="stylesheet">

    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>

    <link href="/CSS/Register.css" rel="stylesheet" />
</head>

<body>

<form id="form1" runat="server">

<div class="register-wrapper">

    <div class="register-card">

        <!-- ซ้าย : ฟอร์ม -->
        <div class="register-left">

            <h1 class="register-title">สมัครสมาชิก</h1>
            <p class="register-sub">กรอกข้อมูลเพื่อสร้างบัญชีใหม่</p>

            <!-- Username -->
            <div class="input-group">
                <span class="icon"><i class="fa fa-user"></i></span>
                <asp:TextBox 
                    ID="txtUsername" 
                    runat="server" 
                    CssClass="register-input" 
                    Placeholder="ชื่อผู้ใช้งาน">
                </asp:TextBox>
            </div>

            <!-- Email -->
            <div class="input-group">
                <span class="icon"><i class="fa fa-envelope"></i></span>
                <asp:TextBox 
                    ID="txtEmail" 
                    runat="server" 
                    CssClass="register-input" 
                    Placeholder="อีเมล">
                </asp:TextBox>
            </div>

            <!-- Password -->
            <div class="input-group">
                <span class="icon"><i class="fa fa-lock"></i></span>
                   <asp:TextBox
                    ID="txtPassword"
                    runat="server"
                    CssClass="register-input"
                    TextMode="Password"
                    ClientIDMode="Static"
                    Placeholder="รหัสผ่าน">
                    </asp:TextBox>
                <span class="toggle-eye" onclick="togglePass('txtPassword', this)">
                    <i class="fa fa-eye"></i>
                </span>
            </div>

            <!-- Confirm Password -->
            <div class="input-group">
                <span class="icon"><i class="fa fa-lock"></i></span>
                    <asp:TextBox
                    ID="txtConfirm"
                    runat="server"
                    CssClass="register-input"
                    TextMode="Password"
                    ClientIDMode="Static"
                    Placeholder="ยืนยันรหัสผ่าน">
                    </asp:TextBox>
                <span class="toggle-eye" onclick="togglePass('txtConfirm', this)">
                    <i class="fa fa-eye"></i>
                </span>
            </div>

            <!-- Button -->
            <asp:Button 
                ID="btnRegister" 
                runat="server" 
                CssClass="register-btn" 
                Text="สมัครสมาชิก"
                OnClick="btnRegister_Click" />

            <p class="login-text">
                มีบัญชีแล้ว? <a href="#" onclick="goToLogin(); return false;">เข้าสู่ระบบ</a>
            </p>

        </div>

        <!-- ขวา : รูป -->
        <div class="register-right">

            <div class="bg-image"></div>
            <div class="register-overlay"></div>

        </div>

    </div>

</div>

</form>
    <script>
        function togglePass(id, el) {
            const box = document.getElementById(id);
            const icon = el.querySelector("i");

            if (!box) return;

            if (box.type === "password") {
                box.type = "text";
                icon.classList.remove("fa-eye");
                icon.classList.add("fa-eye-slash");
            } else {
                box.type = "password";
                icon.classList.remove("fa-eye-slash");
                icon.classList.add("fa-eye");
            }
        }

        function goToLogin() {
            const card = document.querySelector(".register-card");


            if (!card) {
                window.location = "Login.aspx";
                return;
            }


            card.classList.add("slide-out-right");


            setTimeout(() => {
                window.location = "Login.aspx";
            }, 400);
        }
    </script>

</body>
</html>