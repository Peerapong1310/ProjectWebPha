<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPageAdmin.master"
    AutoEventWireup="true" CodeFile="AddProduct.aspx.cs"
    Inherits="Admin_AddProduct" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link rel="stylesheet" href="../CSS/CssAdmin/AddProduct.css" />
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

<div class="admin-container">

    <div class="top-bar">
        <div class="box">
            <span>
                 <i class="fi fi-bs-box"></i>
                 สินค้าทั้งหมด
            </span>
            <strong>
                <asp:Label ID="lblTotal" runat="server" Text="0"></asp:Label>
            </strong>
        </div>

        <div class="search-add">
            <input type="text" placeholder="ค้นหาชื่อสินค้า"
                   id="searchBox" onkeyup="searchTable()" />
            <asp:Button ID="btnShowModal" runat="server"
                Text="เพิ่มสินค้า"
                CssClass="btn-add"
                OnClientClick="openModal(); return false;" />
        </div>
    </div>

    <table id="productTable">
        <thead>
            <tr>
                <th>ID</th>
                <th>ชื่อพระ</th>
                <th>ราคา</th>
                <th style="white-space: nowrap;">คงเหลือ</th> <th>ประเภท</th>
                <th>รูป</th>
                <th>รายละเอียด</th>
                <th>จัดการ</th>
            </tr>
        </thead>
        <tbody>
            <asp:Repeater ID="rptProducts" runat="server" OnItemCommand="rptProducts_ItemCommand">
                <ItemTemplate>
                    <tr>
                        <td><%# Eval("amuletid") %></td>
                        <td><%# Eval("name") %></td>
                        <td>฿<%# Eval("price", "{0:N0}") %></td> <td><%# Eval("StockQuantity") %> </td> 

                        <td><%# Eval("CategoryName") %></td>
                        <td>
                            <img src="<%# ResolveUrl(Eval("image").ToString()) %>" width="50" />
                        </td>
                        <td><%# Eval("description") %></td>
                        <td>
                            <asp:LinkButton 
                            ID="btnEdit"
                            runat="server"
                            CssClass="icon-edit"
                            CommandName="edit"
                            CommandArgument='<%# Eval("amuletid") %>'
                            ToolTip="แก้ไขสินค้า">
                            <i class="fa-solid fa-pen-to-square"></i>
                            </asp:LinkButton>
                            
                            <asp:LinkButton 
                            ID="btnDelete"
                            runat="server"
                            CssClass="icon-delete"
                            CommandName="delete"
                            CommandArgument='<%# Eval("amuletid") %>'
                            OnClientClick="return confirm('คุณแน่ใจหรือไม่ว่าต้องการลบสินค้านี้?');"
                            ToolTip="ลบสินค้า">
                            <i class="fa-solid fa-trash"></i>
                            </asp:LinkButton>
                        </td>

                    </tr>
                </ItemTemplate>
            </asp:Repeater>
        </tbody>
    </table>

    <div class="pagination-box">
        <asp:Button ID="btnPrev" runat="server" Text="< ย้อนกลับ" 
            CssClass="btn-page" OnClick="btnPrev_Click" />
        
        <span class="page-info">
            หน้า <asp:Label ID="lblCurrentPage" runat="server" Text="1"></asp:Label> 
            จาก <asp:Label ID="lblTotalPages" runat="server" Text="1"></asp:Label>
        </span>

        <asp:Button ID="btnNext" runat="server" Text="ถัดไป >" 
            CssClass="btn-page" OnClick="btnNext_Click" />
    </div>

</div>

<div id="modal" class="modal">
    <div class="modal-box">
        <h3>จัดการสินค้า</h3> 
        <asp:HiddenField ID="hfEditID" runat="server" />
    
        <div class="modal-content">
            <asp:TextBox ID="txtName" runat="server" placeholder="ชื่อพระ" CssClass="input-box" />
            
            <div style="display: flex; gap: 10px;">
                <asp:TextBox ID="txtPrice" runat="server" placeholder="ราคา (บาท)" TextMode="Number" CssClass="input-box" style="flex:1;"/>
                <asp:TextBox ID="txtStock" runat="server" placeholder="จำนวน (ชิ้น)" TextMode="Number" CssClass="input-box" style="flex:1;"/>
            </div>

            <label>ประเภทพระ</label>
            <asp:DropDownList 
                ID="ddlCategory" 
                runat="server" 
                CssClass="input-box dropdown">
            </asp:DropDownList>

            <div class="file-upload">
                <label for="fuImage" class="file-btn">
                    📷 เลือกรูปภาพพระเครื่อง
                </label>

                <asp:FileUpload 
                    ID="fuImage" 
                    runat="server" 
                    ClientIDMode="Static"
                    CssClass="file-input" 
                    onchange="showFileName(this)" />

                <span id="fileName" class="file-name">ยังไม่ได้เลือกรูป</span>
            </div>

            <asp:TextBox ID="txtDesc" runat="server" 
                placeholder="รายละเอียด" 
                TextMode="MultiLine" 
                CssClass="input-box desc-box" />
        </div>

        <div class="modal-actions">
            <asp:Button ID="btnAdd" runat="server"
                Text="บันทึกสินค้า"
                CssClass="btn-save"
                OnClick="btnAdd_Click"/>

            <button type="button" onclick="closeModal()" class="btn-cancel">
                ยกเลิก
            </button>
        </div>
    </div>
</div>

</asp:Content>

<asp:Content ID="Content3" ContentPlaceHolderID="scripts" runat="server">
    <script>
        function openModal() {
            document.getElementById("modal").style.display = "block";
        }
        function closeModal() {
            document.getElementById("modal").style.display = "none";
        }
        function searchTable() {
            let input = document.getElementById("searchBox").value.toLowerCase();
            let rows = document.querySelectorAll("#productTable tbody tr");

            rows.forEach(row => {
                let name = row.cells[1].innerText.toLowerCase();
                row.style.display = name.includes(input) ? "" : "none";
            });
        }

        function showFileName(input) {
            const fileName = input.files.length > 0
                ? input.files[0].name
                : "ยังไม่ได้เลือกรูป";

            document.getElementById("fileName").innerText = fileName;
        }
    </script>
</asp:Content>