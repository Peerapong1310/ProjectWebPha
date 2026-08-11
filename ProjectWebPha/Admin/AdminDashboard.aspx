<%@ Page Title="Dashboard ยอดขาย" Language="C#" MasterPageFile="~/MasterPageAdmin.master" AutoEventWireup="true" CodeFile="AdminDashboard.aspx.cs" Inherits="Admin_AdminDashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <link href="../CSS/CssAdmin/AdminDashboard.css" rel="stylesheet" />
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="dashboard-container">
        
        <div class="page-header">
            <h2><i class="fas fa-chart-line"></i> ภาพรวมยอดขาย (Dashboard)</h2>
        </div>

        <div class="stats-grid">
            <div class="stat-card primary">
                <div class="stat-info">
                    <asp:Label ID="lblTotalSales" runat="server" Text="0" Font-Bold="true" Font-Size="X-Large"></asp:Label>
                    <p>ยอดขายรวมทั้งหมด (บาท)</p>
                </div>
                <div class="stat-icon" style="color: #d4af37;"><i class="fas fa-coins"></i></div>
            </div>

            <div class="stat-card success">
                <div class="stat-info">
                    <asp:Label ID="lblTodaySales" runat="server" Text="0" Font-Bold="true" Font-Size="X-Large"></asp:Label>
                    <p>ยอดขายวันนี้ (บาท)</p>
                </div>
                <div class="stat-icon" style="color: #2e7d32;"><i class="fas fa-calendar-day"></i></div>
            </div>

            <div class="stat-card info">
                <div class="stat-info">
                    <asp:Label ID="lblTotalOrders" runat="server" Text="0" Font-Bold="true" Font-Size="X-Large"></asp:Label>
                    <p>จำนวนคำสั่งซื้อทั้งหมด</p>
                </div>
                <div class="stat-icon" style="color: #1976d2;"><i class="fas fa-shopping-basket"></i></div>
            </div>
        </div>

        <div class="chart-section">
            <h3 style="margin: 0 0 20px 0; color: #555;">สถิติยอดขาย 7 วันล่าสุด</h3>
            <div style="height: 300px;">
                <canvas id="salesChart"></canvas>
            </div>
        </div>

        <div class="dashboard-bottom-section">
            
            <div class="section-box" style="flex: 2; min-width: 400px;">
                <h3 style="margin: 0 0 20px 0; color: #555;">รายการคำสั่งซื้อล่าสุด</h3>
                <asp:GridView ID="gvRecentOrders" runat="server" AutoGenerateColumns="False" 
                    CssClass="custom-table" GridLines="None" EmptyDataText="ไม่มีรายการคำสั่งซื้อล่าสุด">
                    <Columns>
                        <asp:BoundField DataField="orderid" HeaderText="รหัส" />
                        <asp:BoundField DataField="orderdate" HeaderText="วันที่" DataFormatString="{0:dd/MM/yy}" />
                        <asp:TemplateField HeaderText="ลูกค้า">
                            <ItemTemplate><%# Eval("CustomerName") %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="ยอดสุทธิ">
                            <ItemTemplate>
                                <span style="font-weight:bold; color:#450A0A;"><%# Eval("totalprice", "{0:N0}") %></span>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="สถานะ">
                            <ItemTemplate>
                                <span class="status-badge st-<%# Eval("orderstatus") %>"><%# Eval("orderstatus") %></span>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>

            <div class="section-box" style="flex: 1; min-width: 300px;">
                <h3 style="margin: 0 0 20px 0; color: #555;">💬 รีวิวล่าสุด</h3>
                <div class="review-grid">
                    <asp:Repeater ID="rptRecentReviews" runat="server">
                        <ItemTemplate>
                            <div class="review-card">
                                <div class="quote-icon">❝</div>
                                <div class="review-header">
                                    <div class="customer-info">
                                        <div class="avatar-circle">
                                            <%# Eval("Username").ToString().Substring(0,1).ToUpper() %>
                                        </div>
                                        <div>
                                            <p class="customer-name"><%# Eval("Username") %></p>
                                            <span class="review-date"><%# Eval("ReviewDate", "{0:d MMM yy}") %></span>
                                        </div>
                                    </div>
                                </div>
                                <div class="review-stars">
                                    <%# GenerateStarHtml(Eval("Rating")) %>
                                </div>
                                <p class="review-comment">"<%# Eval("Comment") %>"</p>
                                <div class="review-product">
                                    <i class="fas fa-receipt"></i> Order #<%# Eval("OrderID") %>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                    
                    <asp:Panel ID="pnlNoReviews" runat="server" Visible="false" style="text-align:center; color:#999; padding:20px;">
                        ยังไม่มีรีวิวเข้ามาเร็วๆ นี้
                    </asp:Panel>
                </div>
            </div>

        </div>

        <asp:HiddenField ID="hfChartLabels" runat="server" />
        <asp:HiddenField ID="hfChartData" runat="server" />

    </div>
</asp:Content>

<asp:Content ID="Content3" ContentPlaceHolderID="scripts" Runat="Server">
    <script>
        document.addEventListener("DOMContentLoaded", function () {
            var ctx = document.getElementById('salesChart').getContext('2d');
            
            var labels = JSON.parse(document.getElementById('<%= hfChartLabels.ClientID %>').value || "[]");
            var data = JSON.parse(document.getElementById('<%= hfChartData.ClientID %>').value || "[]");

            new Chart(ctx, {
                type: 'bar',
                data: {
                    labels: labels,
                    datasets: [{
                        label: 'ยอดขาย (บาท)',
                        data: data,
                        backgroundColor: 'rgba(212, 175, 55, 0.6)',
                        borderColor: 'rgba(212, 175, 55, 1)',
                        borderWidth: 1,
                        borderRadius: 5
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y: { beginAtZero: true, grid: { color: '#f0f0f0' } },
                        x: { grid: { display: false } }
                    },
                    plugins: { legend: { display: false } }
                }
            });
        });
    </script>
</asp:Content>