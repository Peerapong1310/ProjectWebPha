<%@ Page Title="สั่งซื้อสำเร็จ" Language="C#" MasterPageFile="~/MasterPageUser.master" AutoEventWireup="true" CodeFile="OrderSuccess.aspx.cs" Inherits="OrderSuccess" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        /* CSS สำหรับตกแต่งหน้านี้โดยเฉพาะ */
        .success-container {
            text-align: center;
            padding: 60px 20px;
            background-color: #fff;
            border-radius: 8px;
            max-width: 600px;
            margin: 40px auto; /* จัดกึ่งกลางหน้าจอ */
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        }

        .icon-box {
            width: 80px;
            height: 80px;
            background-color: #d4edda; /* สีพื้นหลังเขียวอ่อน */
            border-radius: 50%;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 20px;
        }

        .checkmark {
            color: #28a745; /* สีเขียว */
            font-size: 40px;
            font-weight: bold;
        }

        h1 {
            color: #333;
            font-size: 28px;
            margin-bottom: 10px;
        }

        p {
            color: #666;
            font-size: 16px;
            margin-bottom: 30px;
        }

        .btn-home {
            background-color: darkred;
            color: white;
            padding: 12px 30px;
            text-decoration: none;
            border-radius: 5px;
            font-size: 16px;
            transition: background 0.3s;
            display: inline-block;
            border: none;
            cursor: pointer;
        }

        .btn-home:hover {
            background-color: red;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    
    <div class="success-container">
        <div class="icon-box">
            <span class="checkmark">✓</span>
        </div>

        <h1>ขอบคุณสำหรับการสั่งซื้อ!</h1>
        <p>เราได้รับคำสั่งซื้อของคุณเรียบร้อยแล้ว<br />
           สินค้าจะถูกจัดส่งไปยังที่อยู่ที่คุณระบุไว้โดยเร็วที่สุด</p>

        <asp:Button ID="btnGoHome" runat="server" Text="กลับสู่หน้าหลัก" 
            CssClass="btn-home" PostBackUrl="~/index.aspx" />
    </div>

</asp:Content>

<asp:Content ID="Content3" ContentPlaceHolderID="scripts" Runat="Server">
    </asp:Content>