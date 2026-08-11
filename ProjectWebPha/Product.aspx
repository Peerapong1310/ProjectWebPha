<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPageUser.master"
AutoEventWireup="true" CodeFile="Product.aspx.cs" Inherits="Product" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <link rel="stylesheet" href="CSS/Product.css" />
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">

<div class="shop-container">
    <div class="shop-layout">

        <div class="filter-panel">
            <div class="filter-card">
                <h4>ค้นหา</h4>
                <asp:TextBox ID="txtSearch" runat="server" CssClass="filter-input" placeholder="ค้นหาชื่อพระ..." />
            </div>

            <div class="filter-card">
                <h4>หมวดหมู่</h4>
                <asp:DropDownList ID="ddlFilterCategory" runat="server" CssClass="filter-input custom-select">
                </asp:DropDownList>
            </div>

            <div class="filter-card">
                <h4>ช่วงราคา</h4>
                <div class="slider-box">
                    <span id="minPriceLabel">0 ฿</span>
                    <span id="maxPriceLabel">50,000 ฿</span>
                </div>
                <asp:HiddenField ID="hfMinPrice" runat="server" />
                <asp:HiddenField ID="hfMaxPrice" runat="server" />
                <input type="range" id="priceSlider" min="0" max="50000" step="500" value="50000" oninput="updatePrice(this.value)" />
            </div>

            <div class="filter-card">
                <asp:Button ID="btnFilter" runat="server" Text="ค้นหา" CssClass="btn-filter" OnClick="btnFilter_Click" />
            </div>
        </div>

        <div class="product-area">
            
            <div class="product-result-header">
                <div class="result-count">
                    แสดงทั้งหมด <span><asp:Literal ID="litTotalItems" runat="server">0</asp:Literal></span> รายการ
                </div>
                <div class="result-sort">
                    <span>เรียงตาม :</span>
                    <asp:DropDownList ID="ddlSort" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlSort_SelectedIndexChanged" CssClass="sort-select">
                        <asp:ListItem Value="newest">แนะนำ</asp:ListItem>
                        <asp:ListItem Value="price_asc">ราคาน้อยไปมาก</asp:ListItem>
                        <asp:ListItem Value="price_desc">ราคามากไปน้อย</asp:ListItem>
                        <asp:ListItem Value="name_asc">ชื่อ: ก - ฮ</asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>

            <div class="product-grid">
                <asp:Repeater ID="rptShop" runat="server">
                    <ItemTemplate>
                        <div class="product-card">
                            <div class="product-img">
                                <img src='<%# ResolveUrl(Eval("image").ToString()) %>' alt='<%# Eval("name") %>' />
                                
                                <div style='<%# (Convert.ToInt32(Eval("StockQuantity")) > 0) ? "display:none;" : "position:absolute; top:10px; right:10px; background:red; color:white; padding:5px 10px; border-radius:5px; font-size:12px;" %>'>
                                    SOLD OUT
                                </div>
                            </div>

                            <div class="product-info">
                                <span class="category"><%# Eval("CategoryName") %></span>
                                <h4><%# Eval("name") %></h4>
                                <p class="price">฿<%# string.Format("{0:N0}", Eval("price")) %></p>

                                <button type="button"
                                    class='<%# (Convert.ToInt32(Eval("StockQuantity")) > 0) ? "btn-buy" : "btn-buy sold-out" %>'
                                    <%# (Convert.ToInt32(Eval("StockQuantity")) > 0) ? "" : "disabled" %>
                                    onclick="openModal(
                                        '<%# Eval("amuletid") %>',
                                        '<%# Eval("name") %>',
                                        '<%# Eval("price") %>',
                                        '<%# ResolveUrl(Eval("image").ToString()) %>',
                                        '<%# Eval("CategoryName") %>',
                                        '<%# Eval("description") %>'
                                    )">
                                    <%# (Convert.ToInt32(Eval("StockQuantity")) > 0) ? "ดูรายละเอียด" : "สินค้าหมด" %>
                                </button>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>

            <div class="pagination">
                <asp:Repeater ID="rptPaging" runat="server" OnItemCommand="rptPaging_ItemCommand">
                    <ItemTemplate>
                        <asp:LinkButton ID="lnkPage" runat="server" CommandName="Page" CommandArgument="<%# Container.DataItem %>" CssClass="page-btn">
                            <%# Container.DataItem %>
                        </asp:LinkButton>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>
    </div>
</div>

<div id="productModal" class="modal-overlay">
    <div class="modal-box">
        <span class="close-btn" onclick="closeModal()">×</span>

        <div class="modal-content">
            <div class="modal-image">
                <img id="modalImg" src="" alt="product" />
            </div>

            <div class="modal-info">
                <input type="hidden" id="modalAmuletID" />
                <small id="modalCategory" class="category"></small>
                <h2 id="modalName"></h2>
                <h3 id="modalPrice" class="price"></h3>
                <p id="modalDetail"></p>

                <ul class="modal-feature">
                    <li>✔ รับประกันแท้ตลอดชีพ</li>
                    <li>✔ พร้อมใบรับรอง</li>
                    <li>✔ จัดส่งทั่วไทย</li>
                </ul>

               <button class="buy-btn" onclick="addToCartFromModal()">
                   🛒 เพิ่มลงตะกร้า (ถ้าบูชา)
               </button>
            </div>
        </div>
    </div>
</div>

</asp:Content>

<asp:Content ID="Content3" ContentPlaceHolderID="scripts" Runat="Server">
<script>
    function updatePrice(value) {
        document.getElementById("maxPriceLabel").innerText = parseInt(value).toLocaleString() + " ฿";
        document.getElementById("<%= hfMinPrice.ClientID %>").value = 0;
        document.getElementById("<%= hfMaxPrice.ClientID %>").value = value;
    }

    function openModal(id, name, price, img, category, detail) {
        document.getElementById("modalAmuletID").value = id;
        document.getElementById("modalName").innerText = name;
        document.getElementById("modalPrice").innerText = "฿" + parseInt(price).toLocaleString();
        document.getElementById("modalImg").src = img;
        document.getElementById("modalCategory").innerText = category;
        document.getElementById("modalDetail").innerText = detail;

        var imgEl = document.getElementById("modalImg");
        imgEl.style.transform = "scale(1)";
        imgEl.style.transformOrigin = "center center";

        document.getElementById("productModal").style.display = "flex";
    }

    function closeModal() {
        document.getElementById("productModal").style.display = "none";
    }

    window.onload = function () {
        var slider = document.getElementById("priceSlider");
        if (slider) updatePrice(slider.value);
        refreshCartCount();

        var zoomContainer = document.querySelector('.modal-image');
        var zoomImg = document.getElementById('modalImg');

        if (zoomContainer && zoomImg) {
            zoomContainer.addEventListener("mousemove", function (e) {
                var rect = zoomContainer.getBoundingClientRect();
                var x = e.clientX - rect.left;
                var y = e.clientY - rect.top;

                zoomImg.style.transformOrigin = x + "px " + y + "px";
                zoomImg.style.transform = "scale(2.5)";
            });

            zoomContainer.addEventListener("mouseleave", function () {
                zoomImg.style.transformOrigin = "center center";
                zoomImg.style.transform = "scale(1)";
            });
        }
    };

    function addToCart(amuletId) {
        fetch("Product.aspx/AddToCart", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ amuletId: amuletId })
        })
            .then(res => res.json())
            .then(data => {
                // 1. กรณีไม่ได้ Login
                if (data.d.success === false && data.d.message === "NOT_LOGIN") {
                    alert("กรุณาเข้าสู่ระบบก่อนทำรายการ");
                    window.location.href = "/Account/Login.aspx";
                    return;
                }

                // 2. กรณีสำเร็จ
                if (data.d.success) {
                    alert("เพิ่มสินค้าในตะกร้าแล้ว 🛒");
                    if (typeof updateCartBadge === "function") {
                        updateCartBadge(data.d.count);
                    } else {
                        location.reload();
                    }
                }
                // 3. กรณีไม่สำเร็จ (เช่น ของหมด, เกินสต๊อก) *** แก้ตรงนี้ ***
                else {
                    // ไม่ต้องมีคำว่า "เกิดข้อผิดพลาด" นำหน้า ให้แสดงข้อความจากระบบได้เลย
                    alert(data.d.message);
                }
            })
            .catch(err => {
                console.error(err);
                alert("เกิดข้อผิดพลาดในการเชื่อมต่อ");
            });
    }

    function refreshCartCount() {
        fetch("Product.aspx/GetCartCount", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: "{}"
        })
            .then(res => res.json())
            .then(data => {
                updateCartBadge(data.d.count);
            })
            .catch(err => console.log(err));
    }

    function updateCartBadge(count) {
        var badge = document.getElementById("cartCount");
        if (!badge) return;
        if (count > 0) {
            badge.style.display = "inline-block";
            badge.innerText = count;
        } else {
            badge.style.display = "none";
        }
    }

    function addToCartFromModal() {
        var id = document.getElementById("modalAmuletID").value;
        addToCart(id);
    }
</script>
</asp:Content>