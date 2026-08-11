<%@ Page Title="Manage Users" Language="C#" MasterPageFile="~/MasterPageAdmin.master" AutoEventWireup="true" CodeFile="ManageUser.aspx.cs" Inherits="Admin_ManageUser" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <link rel="stylesheet" type="text/css" href="<%= ResolveUrl("~/CSS/CssAdmin/ManageUser.css") %>" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="page-container">
        
        <h2 class="page-heading">จัดการผู้ใช้งาน</h2>

        <div class="stats-row">
            <div class="stat-item">
                <div class="card-stat">
                    <div class="card-icon icon-users">👥</div>
                    <div class="stat-text">
                        <h4>ผู้ใช้งานทั้งหมด</h4>
                        <asp:Label ID="lblTotalUsers" runat="server" Text="0" CssClass="stat-value"></asp:Label>
                    </div>
                </div>
            </div>
            <div class="stat-item">
                <div class="card-stat">
                    <div class="card-icon icon-admin">🛡️</div>
                    <div class="stat-text">
                        <h4>ผู้ดูแลระบบ</h4>
                        <asp:Label ID="lblTotalAdmins" runat="server" Text="0" CssClass="stat-value"></asp:Label>
                    </div>
                </div>
            </div>
        </div>

        <div class="content-box">
            <div class="search-container">
                <asp:TextBox ID="txtSearch" runat="server" CssClass="search-box" Placeholder="🔍 ค้นหาชื่อ หรือ อีเมล..." AutoPostBack="true" OnTextChanged="txtSearch_TextChanged"></asp:TextBox>
            </div>

            <asp:GridView ID="gvUsers" runat="server" AutoGenerateColumns="False" 
                CssClass="user-table" GridLines="None"
                DataKeyNames="userid"
                OnRowEditing="gvUsers_RowEditing" 
                OnRowCancelingEdit="gvUsers_RowCancelingEdit" 
                OnRowUpdating="gvUsers_RowUpdating" 
                OnRowDeleting="gvUsers_RowDeleting"
                EmptyDataText="ไม่พบข้อมูลผู้ใช้งาน">
                
                <Columns>
                    <%-- 1. คอลัมน์ผู้ใช้งาน --%>
                    <asp:TemplateField HeaderText="ผู้ใช้งาน">
                        <ItemTemplate>
                            <div class="user-flex">
                                <div class="user-avatar">
                                    <%# Eval("username").ToString().Substring(0,1).ToUpper() %>
                                </div>
                                <div>
                                    <div class="user-info-name"><%# Eval("username") %></div>
                                    <div class="user-info-email"><%# Eval("email") %></div>
                                </div>
                            </div>
                        </ItemTemplate>
                        <EditItemTemplate>
                            Name: <asp:TextBox ID="txtEditUsername" runat="server" Text='<%# Bind("username") %>' CssClass="form-control-sm"></asp:TextBox>
                            <div class="mt-1">
                                Email: <asp:TextBox ID="txtEditEmail" runat="server" Text='<%# Bind("email") %>' CssClass="form-control-sm"></asp:TextBox>
                            </div>
                        </EditItemTemplate>
                    </asp:TemplateField>

                    <%-- 2. คอลัมน์บทบาท --%>
                    <asp:TemplateField HeaderText="บทบาท">
                        <ItemTemplate>
                            <span class="badge-role">
                                <%# Convert.ToInt32(Eval("roleid")) == 1 ? "Admin" : "User" %>
                            </span>
                        </ItemTemplate>
                        <EditItemTemplate>
                             <asp:DropDownList ID="ddlRole" runat="server" CssClass="form-control-sm">
                                <asp:ListItem Text="Admin" Value="1"></asp:ListItem>
                                <asp:ListItem Text="User" Value="2"></asp:ListItem>
                            </asp:DropDownList>
                        </EditItemTemplate>
                    </asp:TemplateField>

                    <%-- 3. คอลัมน์สถานะ --%>
                    <asp:TemplateField HeaderText="สถานะ">
                        <ItemTemplate>
                            <span class="badge-status">Active</span>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <%-- 4. คอลัมน์วันที่ --%>
                    <asp:TemplateField HeaderText="วันที่เข้าร่วม">
                        <ItemTemplate>
                            <%# Eval("CreateDate", "{0:dd/MM/yyyy}") %>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <%-- 5. คอลัมน์จัดการ (แก้ไขเป็นไอคอนสวยๆ ตรงนี้) --%>
                    <asp:TemplateField HeaderText="จัดการ" ItemStyle-Width="150px" ItemStyle-HorizontalAlign="Center">
                        
                        <%-- โหมดแสดงผลปกติ --%>
                        <ItemTemplate>
                            <asp:LinkButton ID="btnEdit" runat="server" CommandName="Edit" 
                                CssClass="btn-action edit-icon" ToolTip="แก้ไข">
                                <i class="fa-solid fa-pen-to-square"></i>
                            </asp:LinkButton>

                            <asp:LinkButton ID="btnDelete" runat="server" CommandName="Delete" 
                                CssClass="btn-action delete-icon" ToolTip="ลบ" 
                                OnClientClick="return confirm('คุณแน่ใจหรือไม่ที่จะลบผู้ใช้นี้?');">
                                <i class="fa-solid fa-trash-can"></i>
                            </asp:LinkButton>
                        </ItemTemplate>

                        <%-- โหมดแก้ไขข้อมูล --%>
                        <EditItemTemplate>
                            <asp:LinkButton ID="btnUpdate" runat="server" CommandName="Update" 
                                CssClass="btn-action save-icon" ToolTip="บันทึก">
                                <i class="fa-solid fa-floppy-disk"></i>
                            </asp:LinkButton>
                            
                            <asp:LinkButton ID="btnCancel" runat="server" CommandName="Cancel" 
                                CssClass="btn-action cancel-icon" ToolTip="ยกเลิก">
                                <i class="fa-solid fa-xmark"></i>
                            </asp:LinkButton>
                        </EditItemTemplate>

                    </asp:TemplateField>

                </Columns>
            </asp:GridView>

        </div>
    </div>
</asp:Content>

<asp:Content ID="Content3" ContentPlaceHolderID="scripts" Runat="Server">
</asp:Content>