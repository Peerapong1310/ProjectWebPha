<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPageUser.master" AutoEventWireup="true" CodeFile="index.aspx.cs" Inherits="index" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <link rel="stylesheet" href="Css/index.css" />
     <link href="https://fonts.googleapis.com/css2?family=Kanit:wght@400;600;700&display=swap" rel="stylesheet">
</asp:Content>
<asp:Content ContentPlaceHolderID="scripts" Runat="Server"> 
    <script type="text/javascript">
        // สั่งให้ทำงานเมื่อโหลดหน้าเว็บเสร็จ
        document.addEventListener("DOMContentLoaded", function() {
            console.log("Slider Script: STARTED"); 

            var slides = document.querySelectorAll('.hero-slide');
            console.log("Found slides:", slides.length); 
            // ถ้าเจอน้อยกว่า 2 รูป ไม่ต้องทำอะไร
            if (slides.length < 2) return;

            var currentSlide = 0;
            
            // ฟังก์ชันเลื่อนรูป
            function nextSlide() {
                // 1. เอา active ออกจากรูปเดิม
                slides[currentSlide].classList.remove('active');
                
                // 2. นับเลขรูปถัดไป
                currentSlide = (currentSlide + 1) % slides.length;
                
                // 3. ใส่ active ให้รูปใหม่
                slides[currentSlide].classList.add('active');
                
                console.log("Showing slide:", currentSlide); // เช็คว่าฟังก์ชันถูกเรียกไหม
            }

            // ตั้งเวลาเปลี่ยนรูป
            setInterval(nextSlide, 5000); 
        });
    </script>
</asp:Content>
<asp:Content ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
  <div class="home-wrapper">
    <section class="hero-banner">
        <div class="hero-slide active" style="background-image: url('image/BackGround/shoppha.png');"></div>
        <div class="hero-slide" style="background-image: url('image/BackGround/peple.png');"></div>
        <div class="hero-slide" style="background-image: url('image/BackGround/BackGrond.png');"></div>
    </section>

    <section class="category-section">
    <h2 class="section-title">หมวดหมู่พระเครื่อง</h2>

    <div class="category-grid">
    <a href="Product.aspx?category=พระเครื่อง" class="category-card">
        <img src="image/พระ/พระเครื่องรวม.png" alt="พระเครื่อง" />
        <span>พระเครื่อง</span>
    </a>

    <a href="Product.aspx?category=พระเหรียญ" class="category-card">
        <img src="image/พระ/พระเหรียญ.png" alt="เหรียญ" />
        <span>พระเหรียญ</span>
    </a>

    <a href="Product.aspx?category=พระผง" class="category-card">
        <img src="image/พระ/พระผง.png" alt="พระผง" />
        <span>พระผง</span>
    </a>

    <a href="Product.aspx?category=เครื่องราง" class="category-card">
        <img src="image/พระ/เครื่องราง.png" alt="ตะกรุด" />
        <span>ตะกรุด/เครื่องราง</span>
    </a>
</div>
</section>

    <section class="promo-section">
    <!-- แถบบน -->
    <div class="promo-header">
    <div class="promo-inner">
        <div class="promo-text">
            <h2>โปรโมชั่นพิเศษประจำเดือน</h2>
            <p>ลดสูงสุด 25% สำหรับพระเครื่องทุกชนิด</p>
        </div>
        <a href="Product.aspx" class="promo-btn">ดูสินค้าโปรโมชั่น</a>
    </div>
</div>

    <!-- การ์ดด้านล่าง -->
    <div class="promo-cards">

    <div class="promo-card">
        <div class="promo-icon">
            <i class="fi fi-br-badge-check"></i>
        </div>
        <h3>รับประกันพระแท้</h3>
        <p>
            วัตถุมงคลทุกองค์ผ่านการตรวจสอบอย่างละเอียด  
            รับประกันความแท้ตลอดชีพหากไม่แท้คืนเงินเต็มจำนวน
        </p>
    </div>

    <div class="promo-card">
        <div class="promo-icon">
            <i class="fi fi-br-phone-call"></i>
        </div>
        <h3>ให้คำปรึกษา</h3>
        <p>
            เรามีทีมงานผู้เชี่ยวชาญคอยให้คำแนะนำเกี่ยวกับ  
            พุทธคุณ ประวัติการสร้าง และวิธีการบูชาที่ถูกต้อง
        </p>
    </div>

    <div class="promo-card">
        <div class="promo-icon">
            <i class="fi fi-br-truck-moving"></i>
        </div>
        <h3>จัดส่งรวดเร็ว</h3>
        <p>
            แพ็คสินค้าอย่างดีในบรรจุภัณฑ์ที่แข็งแรง  
            ส่งด้วย EMS ทุกวันมั่นใจได้ว่าพระจะถึงมือท่านอย่างปลอดภัย
        </p>
    </div>

    </div>
</section>
</div>

</asp:Content>
