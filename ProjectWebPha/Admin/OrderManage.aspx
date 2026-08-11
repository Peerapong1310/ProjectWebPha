<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPageAdmin.master" AutoEventWireup="true" CodeFile="OrderManage.aspx.cs" Inherits="Admin_OrderManage" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" />
    <link href="../CSS/CssAdmin/OrderManage.css" rel="stylesheet" type="text/css" />
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>

    <div class="order-container">
        <div class="page-header">
            <div class="page-title">รายการคำสั่งซื้อ (Orders)</div>
            <asp:DropDownList ID="ddlFilter" runat="server" CssClass="filter-box" AutoPostBack="true" OnSelectedIndexChanged="ddlFilter_SelectedIndexChanged">
                <asp:ListItem Value="All">สถานะทั้งหมด</asp:ListItem>
                <asp:ListItem Value="Waiting Verify">รอตรวจสอบยอด</asp:ListItem>
                <asp:ListItem Value="Paid">ชำระเงินแล้ว</asp:ListItem>
                <asp:ListItem Value="Preparing">กำลังเตรียม</asp:ListItem>
                <asp:ListItem Value="Shipped">จัดส่งแล้ว</asp:ListItem>
                <asp:ListItem Value="Cancelled">ยกเลิก</asp:ListItem>
            </asp:DropDownList>

            <%--<asp:Button ID="btnResetAll" runat="server" Text="ล้างข้อมูลทั้งหมด (Reset)" 
            CssClass="btn btn-danger" OnClick="btnResetAll_Click" 
            OnClientClick="return confirm('⚠️ คำเตือน: ข้อมูลการสั่งซื้อทั้งหมดจะถูกลบ!\nรวมถึงประวัติการโอนและรีวิวทั้งหมด\n\nคุณแน่ใจหรือไม่?');" />--%>
        </div>

        <asp:UpdatePanel ID="updGrid" runat="server" UpdateMode="Conditional">
            <ContentTemplate>
                <table class="order-table">
                    <thead>
                        <tr>
                            <th>รหัส/วันที่</th>
                            <th>ลูกค้า</th>
                            <th>ยอดรวม</th>
                            <th>ชำระผ่าน</th>
                            <th>สถานะ</th>
                            <th>จัดการ</th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptOrders" runat="server" OnItemCommand="rptOrders_ItemCommand">
                            <ItemTemplate>
                                <tr class="order-row">
                                    <td>
                                        <div style="font-weight:bold; color:#450A0A;">#<%# Eval("orderid") %></div>
                                        <div style="font-size:14px; color:#888;"><%# Eval("orderdate", "{0:dd/MM/yy HH:mm}") %></div>
                                    </td>
                                    <td>
                                        <div style="font-weight:bold;"><%# Eval("username") %></div> 
                                    </td>
                                    <td style="font-weight:bold; color:#450A0A;"><%# Eval("totalprice", "{0:N0}") %></td>
                                    <td>
                                        <span class="badge-payment"><%# Eval("PaymentMethod") %></span>
                                    </td>
                                    <td>
                                        <span class='status-badge st-<%# Eval("orderstatus").ToString().Replace(" ", "") %>'>
                                            <%# GetThaiStatus(Eval("orderstatus").ToString()) %>
                                        </span>
                                    </td>
                                    <td>
                                        <asp:LinkButton ID="btnView" runat="server" CommandName="ViewDetail" CommandArgument='<%# Eval("orderid") %>' CssClass="btn-view">
                                            <i class="fa-solid fa-chevron-right"></i>
                                        </asp:LinkButton>
                                    </td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
                <asp:Label ID="lblNoData" runat="server" Text="ไม่พบคำสั่งซื้อ" Visible="false" style="text-align:center; display:block; margin-top:30px; color:#999; font-size:20px;"></asp:Label>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>

    <asp:UpdatePanel ID="updModal" runat="server" UpdateMode="Conditional">
        <ContentTemplate>
            <asp:Panel ID="pnlModal" runat="server" Visible="false" CssClass="modal-overlay">
                <div class="modal-content">
                    <div class="modal-header">
                        <div style="font-size:20px; font-weight:bold;">Order #<asp:Label ID="lblModalOrderID" runat="server"></asp:Label></div>
                        <asp:LinkButton ID="btnClose" runat="server" OnClick="btnClose_Click" CssClass="close-btn"><i class="fa-solid fa-times"></i></asp:LinkButton>
                    </div>

                    <div class="modal-body">
                        
                        <div class="status-update-box">
                            <div style="display:flex; justify-content:space-between; width:100%; align-items:center;">
                                <div>
                                    <div style="font-size:14px; color:#666;">สถานะปัจจุบัน</div>
                                    <asp:Label ID="lblCurrentStatus" runat="server" style="font-weight:bold; font-size:18px; color:#c62828;"></asp:Label>
                                </div>
                                <div style="text-align:right;">
                                    <label style="font-size:14px;">เปลี่ยนสถานะใหม่:</label><br />
                                    <asp:DropDownList ID="ddlUpdateStatus" runat="server" CssClass="ddl-status" style="padding:5px;">
                                        <asp:ListItem Value="Waiting Verify">รอตรวจสอบยอด</asp:ListItem>
                                        <asp:ListItem Value="Paid">ชำระเงินแล้ว</asp:ListItem>
                                        <asp:ListItem Value="Preparing">กำลังเตรียมสินค้า</asp:ListItem>
                                        <asp:ListItem Value="Shipped">จัดส่งแล้ว</asp:ListItem>
                                        <asp:ListItem Value="Cancelled">ยกเลิกคำสั่งซื้อ</asp:ListItem>
                                    </asp:DropDownList>
                                    <asp:Button ID="btnSave" runat="server" Text="อัปเดต" CssClass="btn-save" OnClick="btnSave_Click" style="margin-left:5px; background:#450A0A; color:white; border:none; padding:6px 15px; border-radius:4px; cursor:pointer;" />
                                </div>
                            </div>
                        </div>

                        <asp:Panel ID="pnlSlip" runat="server" Visible="false" CssClass="slip-box">
                            <div style="font-weight:bold; margin-bottom:10px; color:#a80000;">
                                <i class="fa-solid fa-file-invoice-dollar"></i> หลักฐานการโอนเงิน (Slip)
                            </div>
                            <asp:Image ID="imgSlip" runat="server" CssClass="slip-img" />
                            <br />
                            <a id="linkFullSlip" runat="server" target="_blank" href="#" style="font-size:12px; color:#666;">คลิกเพื่อดูรูปขนาดเต็ม</a>
                        </asp:Panel>

                        <div style="margin-bottom:15px; border-bottom:1px solid #eee; padding-bottom:10px;">
                            <span class="info-label" style="font-weight:bold;">ข้อมูลลูกค้า & จัดส่ง</span><br />
                            คุณ: <asp:Label ID="lblCustomerName" runat="server"></asp:Label> <br />
                            เบอร์โทร: <asp:Label ID="lblPhone" runat="server"></asp:Label> <br />
                            ที่อยู่: <asp:Label ID="lblAddress" runat="server"></asp:Label> <br />
                            <span style="font-size:14px; color:#888;">วิธีชำระเงิน: <asp:Label ID="lblPayMethod" runat="server" style="color:#000; font-weight:bold;"></asp:Label></span>
                        </div>

                        <div style="padding-top:10px;">
                            <span class="info-label" style="font-weight:bold;">รายการสินค้า</span>
                            <div class="item-list">
                                <asp:Repeater ID="rptItems" runat="server">
                                    <ItemTemplate>
                                        <div class="item-row" style="display:flex; justify-content:space-between; margin-bottom:8px; border-bottom:1px dashed #eee; padding-bottom:5px;">
                                            <div class="item-name" style="display:flex; gap:10px;">
                                                <img src='<%# ResolveUrl(Eval("image").ToString()) %>' alt="img" style="width:40px; height:40px; object-fit:cover; border-radius:4px;" onerror="this.src='../images/no-image.png'" />
                                                <div>
                                                    <%# Eval("name") %> <br />
                                                    <span style="font-size:12px; color:#888;">x <%# Eval("quantity") %></span>
                                                </div>
                                            </div>
                                            <div style="font-weight:bold;">
                                                <%# Eval("unitprice", "{0:N0}") %>
                                            </div>
                                        </div>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </div>
                            
                            <div style="display:flex; justify-content:space-between; margin-top:20px; font-size:20px; font-weight:bold; color:#450A0A;">
                                <div>ยอดสุทธิ</div>
                                <div><asp:Label ID="lblTotal" runat="server"></asp:Label></div>
                            </div>
                        </div>

                    </div>
                </div>
            </asp:Panel>
        </ContentTemplate>
    </asp:UpdatePanel>

</asp:Content>