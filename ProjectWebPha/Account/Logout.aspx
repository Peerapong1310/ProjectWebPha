<%@ Page Title="ออกจากระบบ" Language="C#" AutoEventWireup="true" CodeFile="Logout.aspx.cs" Inherits="Account_Logout" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>ออกจากระบบ | เรือนพระเครื่อง</title>

    <link href="https://fonts.googleapis.com/css2?family=Kanit:wght@400;600;700&display=swap" rel="stylesheet">
    <link rel='stylesheet' href='https://cdn-uicons.flaticon.com/3.0.0/uicons-bold-straight/css/uicons-bold-straight.css'>

    <style>
    * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
        font-family: 'Kanit', sans-serif;
    }

    body {
        min-height: 100vh;
        background: radial-gradient(circle at top left, #b01616, transparent 60%), radial-gradient(circle at bottom right, #450a0a, transparent 60%), linear-gradient(135deg, #7a0d0d, #2a0202);
        display: flex;
        align-items: center;
        justify-content: center;
    }

    .logout-box {
        background: white;
        width: 380px;
        padding: 40px 30px;
        border-radius: 18px;
        /* เพิ่มเงาสีแดงจางๆ */
        box-shadow: 0 20px 40px rgba(69, 10, 10, 0.1);
        text-align: center;
        animation: fadeIn 0.8s ease;
        /* เพิ่มขอบบนสีแดงเข้มเพื่อให้เข้าธีม */
        border-top: 5px solid #450A0A;
    }

    .logout-icon {
        font-size: 64px;
        /* เปลี่ยนไอคอนเป็นสีแดงเข้ม */
        color: #450A0A;
        margin-bottom: 15px;
    }

    .logout-title {
        font-size: 26px;
        font-weight: 700;
        /* เปลี่ยนหัวข้อเป็นสีแดงเข้ม */
        color: #450A0A;
        margin-bottom: 10px;
    }

    .logout-text {
        font-size: 16px;
        color: #666;
        margin-bottom: 25px;
    }

    .countdown {
        font-size: 14px;
        /* เปลี่ยนสีตัวนับถอยหลังให้เข้มขึ้นนิดหน่อย */
        color: #7f8c8d;
        margin-bottom: 25px;
    }

    .login-btn {
        display: inline-block;
        padding: 12px 28px;
        /* เปลี่ยนพื้นหลังปุ่มเป็นสีแดงเข้ม */
        background: #450A0A;
        color: white;
        border-radius: 25px;
        text-decoration: none;
        font-weight: 600;
        transition: 0.3s ease;
        /* เพิ่มเงาปุ่มเล็กน้อย */
        box-shadow: 0 4px 10px rgba(69, 10, 10, 0.2);
    }

    .login-btn:hover {
        /* เปลี่ยนสีตอน Hover เป็นสีแดงที่สว่างขึ้นเล็กน้อย หรือสีทองตามธีม */
        background: #7a0d0d; /* แดงที่สว่างขึ้น */
        /* หรือถ้าอยากได้ hover เป็นสีทอง ให้ใช้บรรทัดล่างนี้แทนครับ */
        /* background: #d4af37; color: #450A0A; */
        transform: translateY(-2px);
        box-shadow: 0 6px 15px rgba(69, 10, 10, 0.3);
    }

    @keyframes fadeIn {
        from {
            opacity: 0;
            transform: translateY(30px);
        }
        to {
            opacity: 1;
            transform: translateY(0);
        }
    }
</style>
</head>
<body>

    <div class="logout-box">
        <div class="logout-icon">
            <i class="fi fi-bs-sign-out-alt"></i>
        </div>

        <div class="logout-title">
            ออกจากระบบเรียบร้อยแล้ว
        </div>

        <div class="logout-text">
            ขอบคุณที่ใช้บริการเรือนพระเครื่อง 🙏<br />
            หวังว่าจะได้ต้อนรับคุณอีกครั้ง
        </div>

        <div class="countdown">
            กำลังพาไปหน้าเข้าสู่ระบบใน <span id="sec">3</span> วินาที...
        </div>

        <a href="Login.aspx" class="login-btn">
            กลับไปหน้า Login
        </a>
    </div>

    <script>
        let sec = 3;
        const span = document.getElementById("sec");

        setInterval(() => {
            sec--;
            span.innerText = sec;

            if (sec <= 0) {
                // แก้ไข Link Redirect
                window.location.href = "Login.aspx";
            }
        }, 1000);
    </script>

</body>
</html>
