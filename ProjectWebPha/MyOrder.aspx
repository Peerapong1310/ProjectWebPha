<%@ Page Title="ประวัติการสั่งซื้อ" Language="C#" MasterPageFile="~/MasterPageUser.master" AutoEventWireup="true" CodeFile="MyOrder.aspx.cs" Inherits="MyOrder" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <link href="css/MyOrder.css" rel="stylesheet" />
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    
    <div class="user-container">
        <h1 class="page-title">📦 ประวัติการสั่งซื้อของฉัน</h1>

        <asp:Label ID="lblMessage" runat="server" Text="" ForeColor="Red"></asp:Label>

        <asp:Repeater ID="rptOrders" runat="server">
            <ItemTemplate>
                <div class="order-card">
                    <div class="order-header">
                        <span class="order-id">คำสั่งซื้อ #<%# Eval("orderid") %></span>
                        <span class="order-date"><%# Eval("orderdate", "{0:dd MMM yyyy HH:mm}") %></span>
                        
                        <span class="status-badge <%# Eval("orderstatus").ToString().ToLower() %>">
                           <%# GetThaiStatus(Eval("orderstatus")) %>
                        </span>
                    </div>

                    <div class="timeline-container">
                        <div class="timeline-line"></div>
                        <div class="timeline-progress" style="width: <%# GetProgressWidth(Eval("orderstatus")) %>;"></div>

                        <div class="timeline-step">
                            <div class="circle <%# GetTimelineClass(Eval("orderstatus"), 1) %>"></div>
                            <p>สั่งซื้อสำเร็จ</p>
                        </div>
                        
                        <div class="timeline-step">
                            <div class="circle <%# GetTimelineClass(Eval("orderstatus"), 2) %>"></div>
                            <p>ชำระเงินแล้ว</p>
                        </div>
                        
                        <div class="timeline-step">
                            <div class="circle <%# GetTimelineClass(Eval("orderstatus"), 3) %>"></div>
                            <p>กำลังจัดเตรียม</p>
                        </div>
                        
                        <div class="timeline-step">
                            <div class="circle <%# GetTimelineClass(Eval("orderstatus"), 4) %>"></div>
                            <p>จัดส่งแล้ว</p>
                        </div>
                    </div>

                    <hr class="divider" />

                    <div class="order-content">
                        <div>
                            <h4 class="product-name">
                                <%# Eval("FirstItemName") %>
                            </h4>
                        </div>

                        <div class="shipping-info">
                            <div class="shipping-header">
                                <i class="fas fa-map-marker-alt"></i> ที่อยู่จัดส่ง:
                            </div>
                            <div>
                                <strong>คุณ <%# Eval("ShipName") %></strong> (<%# Eval("ShipPhone") %>) <br />
                                <%# Eval("ShipDistrict") %> <%# Eval("ShipProvince") %> <%# Eval("ShipZip") %>
                            </div>
                        </div>

                        <div style="display: flex; justify-content: space-between; align-items: flex-end; margin-top: 15px;">
                            
                            <div>
                                <asp:Panel ID="pnlReview" runat="server" 
                                Visible='<%# 
                                Eval("orderstatus").ToString().ToLower() == "completed" || 
                                Eval("orderstatus").ToString().ToLower() == "delivered" || 
                                Eval("orderstatus").ToString().ToLower() == "shipped" 
                                %>'>
                                    <button type="button" class="btn-review" onclick="openReviewModal('<%# Eval("orderid") %>')">
                                    ⭐ รีวิวสินค้า
                                    </button>
                                </asp:Panel>
                            </div>

                            <p class="total-price">
                                ยอดสุทธิ: <span class="price-text"><%# Eval("totalprice", "{0:N0}") %> บาท</span>
                            </p>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>

        <asp:Panel ID="pnlNoOrders" runat="server" Visible="false" style="text-align:center; margin-top:50px;">
            <h3 style="color:#aaa;">คุณยังไม่มีประวัติการสั่งซื้อ</h3>
            <a href="Product.aspx" style="color:#8B0000; text-decoration:underline;">เลือกเช่าบูชาพระเครื่อง</a>
        </asp:Panel>
    </div>

    <div id="reviewModal" class="modal-overlay" style="display:none;">
        <div class="modal-box">
            <span class="close-modal" onclick="closeReviewModal()">&times;</span>
            
            <h2 style="color:#333; margin-bottom:10px;">ให้คะแนนความพึงพอใจ</h2>
            <p style="color:#666;">ออเดอร์หมายเลข: <span id="displayOrderId" style="font-weight:bold; color:#d35400;"></span></p>
            
            <div class="star-rating" id="starRating">
                <span data-value="1">★</span>
                <span data-value="2">★</span>
                <span data-value="3">★</span>
                <span data-value="4">★</span>
                <span data-value="5">★</span>
            </div>

            <asp:TextBox ID="txtReviewComment" runat="server" TextMode="MultiLine" CssClass="review-textarea" placeholder="เขียนรีวิวสินค้าและความประทับใจ..." ClientIDMode="Static"></asp:TextBox>
            
            <asp:HiddenField ID="hfReviewOrderId" runat="server" ClientIDMode="Static" />
            <asp:HiddenField ID="hfReviewScore" runat="server" ClientIDMode="Static" Value="5" />

            <asp:Button ID="btnSubmitReview" runat="server" Text="ยืนยันการรีวิว" CssClass="btn-submit-review" OnClick="btnSubmitReview_Click" />
        </div>
    </div>

</asp:Content>

<asp:Content ID="Content3" ContentPlaceHolderID="scripts" Runat="Server">
<script type="text/javascript">

    // รอให้หน้าเว็บโหลดเสร็จก่อนเริ่มทำงาน
    document.addEventListener("DOMContentLoaded", function () {

        // จัดการการคลิกดาว
        const stars = document.querySelectorAll('#starRating span');
        stars.forEach(star => {
            star.addEventListener('click', function () {
                const value = this.getAttribute('data-value');

                // เก็บค่าคะแนนลง HiddenField
                document.getElementById('hfReviewScore').value = value;

                // เปลี่ยนสีดาว
                highlightStars(value);
            });
        });

        // ปิด Modal เมื่อคลิกพื้นหลังสีดำ
        window.onclick = function (event) {
            var modal = document.getElementById('reviewModal');
            if (event.target == modal) {
                closeReviewModal();
            }
        }
    });

    // ฟังก์ชันเปิด Modal
    function openReviewModal(orderId) {
        var modal = document.getElementById('reviewModal');
        modal.style.display = 'flex'; // แสดง Modal แบบ Flex เพื่อให้อยู่กลางจอ

        // แสดงเลข Order ID บนหน้าจอ
        document.getElementById('displayOrderId').innerText = '#' + orderId;

        // เก็บค่า Order ID ลง HiddenField เพื่อส่งไป C#
        document.getElementById('hfReviewOrderId').value = orderId;

        // รีเซ็ตค่าดาวเป็น 5 ดวง และล้างข้อความเก่า
        highlightStars(5);
        document.getElementById('hfReviewScore').value = 5;
        document.getElementById('txtReviewComment').value = '';
    }

    // ฟังก์ชันปิด Modal
    function closeReviewModal() {
        document.getElementById('reviewModal').style.display = 'none';
    }

    // ฟังก์ชันเปลี่ยนสีดาวตามคะแนน
    function highlightStars(count) {
        const stars = document.querySelectorAll('#starRating span');
        stars.forEach(star => {
            if (parseInt(star.getAttribute('data-value')) <= parseInt(count)) {
                star.classList.add('active'); // ใส่ class active (สีทอง)
            } else {
                star.classList.remove('active'); // เอา class active ออก (สีเทา)
            }
        });
    }

</script>
</asp:Content>