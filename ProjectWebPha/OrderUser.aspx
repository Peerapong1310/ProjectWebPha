<%@ Page Title="ยืนยันคำสั่งซื้อ" Language="C#" MasterPageFile="~/MasterPageUser.master" AutoEventWireup="true" CodeFile="OrderUser.aspx.cs" Inherits="OrderUser" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <link href="https://fonts.googleapis.com/css2?family=Kanit:wght@300;400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    
    <link href="css/OrderUser.css" rel="stylesheet" type="text/css" />
    
    <style>
        /* CSS เพิ่มเติมเฉพาะหน้านี้สำหรับการสลับแสดงผล */
        .payment-detail-box {
            display: none; /* ซ่อนไว้เป็นค่าเริ่มต้น */
            margin-top: 20px;
            padding-top: 20px;
            border-top: 1px dashed #ddd;
            animation: fadeIn 0.4s ease;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(-5px); }
            to { opacity: 1; transform: translateY(0); }
        }

        /* จัดระเบียบ Form บัตรเครดิต */
        .credit-form-row {
            display: flex; gap: 15px; margin-bottom: 10px;
        }
        
        /* จัดระเบียบ PromptPay */
        .qr-section {
            text-align: center;
        }
        .qr-image {
            width: 180px;
            border: 1px solid #eee;
            padding: 10px;
            margin-bottom: 10px;
            border-radius: 8px;
        }
        .upload-section {
            background: #f8f9fa;
            padding: 15px;
            border-radius: 8px;
            text-align: left;
            margin-top: 10px;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">

    <div class="checkout-container">
        
        <div class="card-box">
            <div class="card-title">
                <i class="fa-solid fa-location-dot"></i> 
                ที่อยู่จัดส่ง
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label>ชื่อจริง</label>
                    <asp:TextBox ID="txtFirstName" runat="server" CssClass="form-control" placeholder="สมชาย"></asp:TextBox>
                </div>
                <div class="form-group">
                    <label>นามสกุล</label>
                    <asp:TextBox ID="txtLastName" runat="server" CssClass="form-control" placeholder="ใจดี"></asp:TextBox>
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label>อีเมล</label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" placeholder="example@gmail.com"></asp:TextBox>
                </div>
                <div class="form-group">
                    <label>เบอร์โทรศัพท์</label>
                    <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" placeholder="089-xxx-xxxx"></asp:TextBox>
                </div>
            </div>

            <div class="form-group" style="margin-bottom: 20px;">
                <label>ที่อยู่</label>
                <asp:TextBox ID="txtAddress" runat="server" CssClass="form-control" placeholder="เลขที่บ้าน , หมู่บ้าน , ถนน , ซอย"></asp:TextBox>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label>เขต / จังหวัด</label>
                    <asp:TextBox ID="txtProvince" runat="server" CssClass="form-control" placeholder="ดินแดง , กรุงเทพมหานคร"></asp:TextBox>
                </div>
                <div class="form-group">
                    <label>รหัสไปรษณีย์</label>
                    <asp:TextBox ID="txtZipCode" runat="server" CssClass="form-control" placeholder="10400"></asp:TextBox>
                </div>
            </div>
        </div>

        <div class="card-box">
            <div class="card-title">
                <i class="fa-solid fa-truck"></i>
                รูปแบบการจัดส่ง
            </div>

            <label class="shipping-option <%= rbStandard.Checked ? "active" : "" %>">
                <div class="ship-info">
                    <div class="ship-icon-circle">
                        <i class="fa-solid fa-truck-fast"></i>
                    </div>
                    <div class="ship-text">
                        <h4>Standard Delivery</h4>
                        <span>ได้รับภายใน 3 - 5 วันทำการ</span>
                    </div>
                </div>
                <div style="display:flex; align-items:center; gap:15px;">
                    <span class="price-tag">ฟรี</span>
                    <div class="custom-radio"></div>
                </div>
                <asp:RadioButton ID="rbStandard" runat="server" GroupName="Shipping" Checked="true" AutoPostBack="true" OnCheckedChanged="CalculateTotal" CssClass="hidden-radio" />
            </label>

            <label class="shipping-option <%= rbExpress.Checked ? "active" : "" %>">
                <div class="ship-info">
                    <div class="ship-icon-circle grey">
                        <i class="fa-solid fa-bolt"></i>
                    </div>
                    <div class="ship-text">
                        <h4>Express Delivery</h4>
                        <span>ได้รับภายใน 1 - 2 วันทำการ</span>
                    </div>
                </div>
                <div style="display:flex; align-items:center; gap:15px;">
                    <span class="price-tag">+50฿</span>
                    <div class="custom-radio"></div>
                </div>
                <asp:RadioButton ID="rbExpress" runat="server" GroupName="Shipping" AutoPostBack="true" OnCheckedChanged="CalculateTotal" CssClass="hidden-radio" />
            </label>
        </div>

        <div class="card-box">
            <div class="card-title">
                <i class="fa-regular fa-credit-card"></i>
                วิธีการชำระเงิน
            </div>

            <div class="payment-grid">
                <label class="payment-box" id="boxCredit">
                    <i class="fa-regular fa-credit-card"></i>
                    <span>บัตรเครดิต</span>
                    <asp:RadioButton ID="rbCreditCard" runat="server" GroupName="PaymentMethod" CssClass="hidden-radio" ClientIDMode="Static" onclick="togglePayment('credit')" />
                </label>

                <label class="payment-box" id="boxPromptPay">
                    <i class="fa-solid fa-qrcode"></i>
                    <span>QR PromptPay</span>
                    <asp:RadioButton ID="rbPromptPay" runat="server" GroupName="PaymentMethod" CssClass="hidden-radio" ClientIDMode="Static" onclick="togglePayment('promptpay')" />
                </label>

                <label class="payment-box" id="boxCOD">
                    <i class="fa-solid fa-money-bill-wave"></i>
                    <span>ปลายทาง (COD)</span>
                    <asp:RadioButton ID="rbCOD" runat="server" GroupName="PaymentMethod" CssClass="hidden-radio" ClientIDMode="Static" onclick="togglePayment('cod')" Checked="true" />
                </label>
            </div>

            <div id="divCreditCard" class="payment-detail-box">
                <h4 style="margin-bottom:15px; color:#333;">กรอกข้อมูลบัตรเครดิต</h4>
                <div class="credit-form-row">
                    <div class="form-group" style="flex:2;">
                        <label>หมายเลขบัตร</label>
                        <asp:TextBox ID="txtCardNo" runat="server" CssClass="form-control" placeholder="0000 0000 0000 0000" MaxLength="16"></asp:TextBox>
                    </div>
                    <div class="form-group" style="flex:1;">
                        <label>ชื่อหน้าบัตร</label>
                        <asp:TextBox ID="txtCardName" runat="server" CssClass="form-control" placeholder="YOUR NAME"></asp:TextBox>
                    </div>
                </div>
                <div class="credit-form-row">
                    <div class="form-group">
                        <label>วันหมดอายุ (MM/YY)</label>
                        <asp:TextBox ID="txtCardExp" runat="server" CssClass="form-control" placeholder="MM/YY"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label>CVV</label>
                        <asp:TextBox ID="txtCardCVV" runat="server" CssClass="form-control" placeholder="123" MaxLength="3"></asp:TextBox>
                    </div>
                </div>
            </div>

            <div id="divPromptPay" class="payment-detail-box">
                <div class="qr-section">
                    <h4 style="color:#00427a; margin-bottom:10px;">สแกน QR เพื่อชำระเงิน</h4>
                    
                    <img src="https://upload.wikimedia.org/wikipedia/commons/d/d0/QR_code_for_mobile_English_Wikipedia.svg" class="qr-image" alt="QR Code" />
                    
                    <p style="font-size:18px;">ยอดชำระ: <strong><asp:Label ID="lblQRAmount" runat="server" Text="0.00"></asp:Label> บาท</strong></p>
                    
                    <div class="upload-section">
                        <label style="font-weight:bold; color:#d35400;">* กรุณาแนบหลักฐานการโอนเงิน (สลิป)</label>
                        <asp:FileUpload ID="fuSlip" runat="server" CssClass="form-control" style="background:white; margin-top:5px;" />
                        <small style="color:gray;">รองรับไฟล์ .jpg หรือ .png เท่านั้น</small>
                    </div>
                </div>
            </div>

            <div id="divCOD" class="payment-detail-box" style="text-align:center; color:green;">
                <i class="fa-solid fa-check-circle" style="font-size:30px; margin-bottom:10px;"></i>
                <p>เตรียมเงินสดไว้ชำระเมื่อได้รับสินค้า</p>
            </div>

        </div>

        <div class="card-box">
            <div class="card-title">
                สรุปรายการคำสั่งซื้อ (<asp:Label ID="lblItemCount" runat="server" Text="0"></asp:Label> รายการ)
            </div>
            
            <asp:Repeater ID="rptOrderSummary" runat="server">
                <ItemTemplate>
                    <div class="summary-item">
                        <span><%# Eval("Name") %> x <%# Eval("Quantity") %></span>
                        <span>฿<%# Eval("TotalPrice", "{0:N2}") %></span>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
            
            <div class="summary-divider"></div>

            <div class="summary-item" style="color:#999; font-size:14px;">
                <span>ค่าสินค้า (Subtotal)</span>
                <asp:Label ID="lblSubTotal" runat="server" Text="0.00"></asp:Label>
            </div>
            
            <div class="summary-item" style="color:#999; font-size:14px;">
                <span>ค่าจัดส่ง (Shipping)</span>
                <asp:Label ID="lblShippingCost" runat="server" Text="ฟรี" CssClass="text-green"></asp:Label>
            </div>

            <div class="summary-divider"></div>

            <div class="total-row">
                <span>ยอดสุทธิ (Total)</span>
                <asp:Label ID="lblGrandTotal" runat="server" CssClass="total-price" Text="0.00"></asp:Label>
            </div>
            
            <div style="text-align: right; margin-bottom: 10px;">
                <asp:Label ID="lblError" runat="server" ForeColor="Red" Font-Size="16px" Font-Bold="true"></asp:Label>
            </div>

            <asp:Button
                ID="btnConfirmOrder"
                runat="server"
                Text="ยืนยันคำสั่งซื้อ"
                CssClass="btn-confirm"
                OnClick="btnConfirmOrder_Click"
                OnClientClick="if (!validateForm()) return false;" 
                CausesValidation="false"
                UseSubmitBehavior="false" />

        </div>

    </div>

    <script>
        // ฟังก์ชันจัดการ UI เมื่อคลิกเลือก (Client Side)
        function togglePayment(method) {
            // 1. จัดการเรื่องสีของกล่อง (Active Class)
            var boxes = document.querySelectorAll('.payment-box');
            boxes.forEach(b => b.classList.remove('active'));

            if (method === 'credit') document.getElementById('boxCredit').classList.add('active');
            if (method === 'promptpay') document.getElementById('boxPromptPay').classList.add('active');
            if (method === 'cod') document.getElementById('boxCOD').classList.add('active');

            // 2. จัดการเรื่องการโชว์ฟอร์ม (Show/Hide Details)
            document.getElementById('divCreditCard').style.display = 'none';
            document.getElementById('divPromptPay').style.display = 'none';
            document.getElementById('divCOD').style.display = 'none';

            if (method === 'credit') {
                document.getElementById('divCreditCard').style.display = 'block';
            }
            else if (method === 'promptpay') {
                document.getElementById('divPromptPay').style.display = 'block';
                // อัปเดตยอดเงิน QR ให้ตรงกับยอดรวม (Realtime)
                var total = document.getElementById('<%= lblGrandTotal.ClientID %>').innerText;
                document.getElementById('<%= lblQRAmount.ClientID %>').innerText = total;
            }
            else if (method === 'cod') {
                document.getElementById('divCOD').style.display = 'block';
            }
        }

        // โหลดหน้าเว็บมาครั้งแรก ให้เช็คว่า Radio ตัวไหนถูกเลือกอยู่
        document.addEventListener("DOMContentLoaded", function () {
            if (document.getElementById('<%= rbCreditCard.ClientID %>').checked) togglePayment('credit');
            else if (document.getElementById('<%= rbPromptPay.ClientID %>').checked) togglePayment('promptpay');
            else togglePayment('cod');
        });

        // ฟังก์ชันตรวจสอบการกรอกข้อมูลก่อนกดยืนยัน
        function validateForm() {
            // ดึงค่าจาก TextBox ต่างๆ และตัดช่องว่างหน้า-หลัง (trim)
            var fname = document.getElementById('<%= txtFirstName.ClientID %>').value.trim();
            var lname = document.getElementById('<%= txtLastName.ClientID %>').value.trim();
            var email = document.getElementById('<%= txtEmail.ClientID %>').value.trim();
            var phone = document.getElementById('<%= txtPhone.ClientID %>').value.trim();
            var address = document.getElementById('<%= txtAddress.ClientID %>').value.trim();
            var province = document.getElementById('<%= txtProvince.ClientID %>').value.trim();
            var zipcode = document.getElementById('<%= txtZipCode.ClientID %>').value.trim();

            // 1. ตรวจสอบข้อมูลที่อยู่
            if (fname === "" || lname === "" || email === "" || phone === "" || address === "" || province === "" || zipcode === "") {
                alert("กรุณากรอกข้อมูลที่อยู่จัดส่งให้ครบถ้วนก่อนทำการสั่งซื้อ");
                return false; // ยกเลิกการกดปุ่ม (ไม่ส่งข้อมูลไป Server)
            }

            // 2. ตรวจสอบบัตรเครดิต ถ้าเลือกวิธีชำระเป็นบัตรเครดิต
            if (document.getElementById('<%= rbCreditCard.ClientID %>').checked) {
                var cardNo = document.getElementById('<%= txtCardNo.ClientID %>').value.trim();
                var cardName = document.getElementById('<%= txtCardName.ClientID %>').value.trim();
                var cardExp = document.getElementById('<%= txtCardExp.ClientID %>').value.trim();
                var cardCVV = document.getElementById('<%= txtCardCVV.ClientID %>').value.trim();
                
                if (cardNo === "" || cardName === "" || cardExp === "" || cardCVV === "") {
                    alert("กรุณากรอกข้อมูลบัตรเครดิตให้ครบถ้วน");
                    return false;
                }
            }

            // 3. ตรวจสอบการแนบสลิป ถ้าเลือกวิธีชำระเป็น PromptPay
            if (document.getElementById('<%= rbPromptPay.ClientID %>').checked) {
                var slip = document.getElementById('<%= fuSlip.ClientID %>').value;
                if (slip === "") {
                    alert("กรุณาแนบหลักฐานการโอนเงิน (สลิป)");
                    return false;
                }
            }

            // ถ้ากรอกครบทุกอย่างแล้ว ให้ปุ่มทำงานตามปกติ (ส่งข้อมูลไป C#)
            return true;
        }
    </script>

</asp:Content>

<asp:Content ID="Content3" ContentPlaceHolderID="scripts" Runat="Server">
</asp:Content>