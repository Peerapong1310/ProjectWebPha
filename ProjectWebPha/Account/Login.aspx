<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Login.aspx.cs" Inherits="Account_Login" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>เข้าสู่ระบบ | เรือนพระเครื่อง</title>

    <link rel="stylesheet" href="../CSS/Login.css" />
    <link href="https://fonts.googleapis.com/css2?family=Charm:wght@400;700&family=Kanit:wght@400;600;700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Thai+Sadith&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Chonburi&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Charm:wght@400;700&family=TH+Sarabun+New:wght@400;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>

</head>
<body>

<form id="form1" runat="server">

<div class="login-wrapper">

    <div class="login-card">
        <a href="javascript:void(0)" class="back-home" onclick="goHome()">← กลับหน้าหลัก</a>
        <div class="login-left">

            <div class="bg-slider">
                <div class="bg-slide active" style="background-image:url('/image/Login/พระเครื่อง.png')"></div>
                <div class="bg-slide" style="background-image:url('/image/Login/พระเครื่อง 2.png')"></div>
            </div>

            <div class="login-overlay"></div>

            <div class="login-brand">
                 <h2 class="brand-title">เรือนพระเครื่อง</h2>
                <p>
                    ศูนย์รวมพระเครื่อง พระบูชา และเครื่องรางของขลัง<br />
                    จากแหล่งมาตรฐานแท้จริง รับประกันความแท้ 100%<br />
                    บริการจัดส่งทั่วประเทศ
                </p>
            </div>

        </div>

        <div class="login-right">
            <h1 class="welcome-title">ยินดีต้อนรับกลับมา</h1>
            <p class="subtext">กรุณาเข้าสู่ระบบเพื่อทำการเช่าพระและจัดการบัญชีของคุณ</p>

            <asp:TextBox 
                ID="txtUsername" 
                runat="server" 
                CssClass="login-input" 
                Placeholder="ชื่อผู้ใช้งาน">
            </asp:TextBox>

            <div class="password-container">
                <asp:TextBox 
                    ID="txtPassword" 
                    runat="server" 
                    CssClass="login-input" 
                    TextMode="Password" 
                    Placeholder="รหัสผ่าน"
                    ClientIDMode="Static"> 
                </asp:TextBox>

                <span class="toggle-icon" onclick="togglePassword()">
                    <i id="eyeIcon" class="fa fa-eye"></i>
                </span>
            </div>

            <div class="login-options">
                <label>
                    <asp:CheckBox ID="chkRemember" runat="server" />
                    จดจำฉันไว้
                </label>
                <a href="javascript:void(0)" onclick="goForgot()">ลืมรหัสผ่าน?</a>
            </div>

           <asp:Button 
            ID="btnLogin" 
            runat="server" 
            CssClass="login-btn" 
            Text="เข้าสู่ระบบ" 
            OnClick="btnLogin_Click" 
            OnClientClick="return validateLogin()" />

            <p class="register-text">
                ยังไม่มีบัญชี? <a href="javascript:void(0)" onclick="goRegister()">สมัครสมาชิก</a>
            </p>
        </div>

    </div>
</div>

    <script>
        // Slider Logic
        let slides = document.querySelectorAll('.bg-slide');
        let index = 0;

        setInterval(() => {
            if (slides.length > 0) {
                slides[index].classList.remove('active');
                index = (index + 1) % slides.length;
                slides[index].classList.add('active');
            }
        }, 4000); // เปลี่ยนรูปทุก 4 วินาที

        // 1. ไปหน้าสมัครสมาชิก
        function goRegister() {
            const card = document.querySelector('.login-card');
            if (card) {
                card.classList.add('slide-out-right');
                setTimeout(() => {
                    window.location.href = "Register.aspx";
                }, 600);
            }
        }

        // 2. ไปหน้าลืมรหัสผ่าน (เพิ่มใหม่)
        function goForgot() {
            const card = document.querySelector('.login-card');
            if (card) {
                // ใช้ Animation เดียวกับ Register คือเลื่อนออกขวา
                card.classList.add('slide-out-right');
                setTimeout(() => {
                    window.location.href = "ForgotPassword.aspx";
                }, 600);
            }
        }

        // 3. กลับหน้าหลัก
        function goHome() {
            const card = document.querySelector('.login-card');
            if (card) {
                card.classList.add('slide-out-left');
                setTimeout(() => {
                    window.location.href = "../index.aspx";
                }, 600);
            }
        }

        // 4. ตรวจสอบก่อนกดปุ่ม Login
        function validateLogin() {
            var userBox = document.getElementById('<%= txtUsername.ClientID %>');
            var passBox = document.getElementById('<%= txtPassword.ClientID %>');
            var isValid = true; 

            // เช็คชื่อผู้ใช้
            if (userBox.value.trim() === "") {
                userBox.classList.add("input-error"); 
                isValid = false; 
            } else {
                userBox.classList.remove("input-error"); 
            }

            // เช็ครหัสผ่าน
            if (passBox.value.trim() === "") {
                passBox.classList.add("input-error"); 
                isValid = false; 
            } else {
                passBox.classList.remove("input-error"); 
            }

            // สรุปผล
            if (!isValid) {
                if (userBox.value.trim() === "") {
                    userBox.focus();
                } else if (passBox.value.trim() === "") {
                    passBox.focus();
                }
                return false; 
            }
            return true; 
        }

        // ลบขอบแดงเมื่อเริ่มพิมพ์
        document.addEventListener("DOMContentLoaded", function() {
            var inputs = [
                document.getElementById('<%= txtUsername.ClientID %>'),
                document.getElementById('<%= txtPassword.ClientID %>')
            ];

            inputs.forEach(function (input) {
                if (input) {
                    input.addEventListener("input", function () {
                        this.classList.remove("input-error");
                    });
                }
            });
        });

        // เปิด/ปิด รหัสผ่าน
        function togglePassword() {
            var passInput = document.getElementById("txtPassword");
            var icon = document.getElementById("eyeIcon");

            if (!passInput || !icon) return;

            if (passInput.type === "password") {
                passInput.type = "text";
                icon.classList.remove("fa-eye");
                icon.classList.add("fa-eye-slash");
            } else {
                passInput.type = "password";
                icon.classList.remove("fa-eye-slash");
                icon.classList.add("fa-eye");
            }
        }
    </script>

</form>
     
</body>
</html>