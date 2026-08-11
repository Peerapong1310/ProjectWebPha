<%@ Page Title="ประวัติร้านและช่องทางการติดต่อ" Language="C#" MasterPageFile="~/MasterPageUser.master" AutoEventWireup="true" CodeFile="History.aspx.cs" Inherits="History" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <link rel="stylesheet" href="Css/History.css" />
    
    <link rel='stylesheet' href='https://cdn-uicons.flaticon.com/uicons-regular-rounded/css/uicons-regular-rounded.css'>
    <link rel='stylesheet' href='https://cdn-uicons.flaticon.com/uicons-bold-rounded/css/uicons-bold-rounded.css'>
    <link rel='stylesheet' href='https://cdn-uicons.flaticon.com/uicons-brands/css/uicons-brands.css'>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    
    <section class="history-hero">
        <div class="hero-content">
            <h1 class="hero-title">ตำนานแห่งศรัทธา... สู่ความล้ำค่าที่สัมผัสได้</h1>
            <p class="hero-subtitle">
                "มรดกทางวัฒนธรรม ที่ส่งต่อด้วยความซื่อสัตย์<br>
                และความรู้จริงตลอดระยะเวลากว่า 10 ปี"
            </p>
        </div>
    </section>

    <section class="about-section">
        <div class="container-custom">
            
            <div class="about-content">
                <div class="section-header">
                    <h2 class="section-title">กำเนิดจากความศรัทธา</h2>
                </div>
                
                <p style="text-indent: 0;">
                <span class="drop-cap">ย้</span>อนกลับไปเมื่อกว่า 10 ปีก่อน จุดเริ่มต้นของ <strong>"ร้านพระเครื่องของเรา"</strong> ไม่ได้เริ่มจากการทำธุรกิจ 
                แต่เกิดจากความศรัทธาอันแรงกล้าที่มีต่อครูบาอาจารย์ และความหลงใหลในพุทธศิลป์ของวัตถุมงคลไทย
                </p>
                <p>
                    จากนักสะสมที่ใช้เวลาว่างทุกนาทีในการส่องกล้อง ศึกษาเนื้อหา มวลสาร และตำหนิพิมพ์ทรง 
                    จนเริ่มเป็นที่ยอมรับ เราได้เรียนรู้สัจธรรมข้อหนึ่งว่า <strong>"พระแท้"</strong> นั้นมีค่ามากกว่าราคาค่างวด 
                    แต่มันคือ <em>"ความสบายใจ"</em> และ <em>"ที่พึ่งทางใจ"</em> ของผู้ที่ได้ครอบครอง
                </p>
                <p>
                    วันนี้ เราจึงเปิดร้านนี้ขึ้นด้วยปณิธานเดิม คือการเป็น <strong>"สะพานบุญ"</strong> ส่งต่อวัตถุมงคลที่ผ่านการคัดสรรแล้วว่า 
                    "แท้ ดูง่าย และเปี่ยมด้วยพุทธคุณ" ให้กับพี่น้องชาวพุทธทุกท่าน ด้วยความซื่อสัตย์สุจริต
                </p>
                
                 <div style="text-align: right; margin-top: 50px;">
                     <p style="font-size: 1.5rem; color: var(--primary-red); font-weight: 600;">
                         - ผู้บริหารร้าน -
                     </p>
                 </div>
            </div>

        </div>
    </section>

    <section class="expertise-section">
        <div class="container-custom">
            <div class="section-header">
                <h3>สิ่งที่เราเชี่ยวชาญ</h3>
            </div>
            <div class="expertise-grid">
                <div class="expertise-item">
                    <div class="expertise-icon"><i class="fi fi-br-search-alt"></i></div>
                    <h4>ชำนาญการดูพระ</h4>
                    <p>แม่นยำในพิมพ์ทรงและเนื้อหา แยกแยะพระแท้-เก๊ ได้อย่างเด็ดขาด</p>
                </div>
                <div class="expertise-item">
                    <div class="expertise-icon"><i class="fi fi-br-book-alt"></i></div>
                    <h4>รู้ลึกประวัติการสร้าง</h4>
                    <p>ให้ข้อมูลที่ถูกต้อง เจาะลึกถึงจำนวนการสร้างและพิธีกรรม</p>
                </div>
                <div class="expertise-item">
                    <div class="expertise-icon"><i class="fi fi-br-trophy"></i></div>
                    <h4>การันตีด้วยรางวัล</h4>
                    <p>มีประสบการณ์ส่งพระเข้าประกวดและได้รับรางวัลการันตีมากมาย</p>
                </div>
                <div class="expertise-item">
                    <div class="expertise-icon"><i class="fi fi-br-users-alt"></i></div>
                    <h4>เครือข่ายกว้างขวาง</h4>
                    <p>สามารถจัดหาวัตถุมงคลหายากตามใบสั่งได้จากทั่วประเทศ</p>
                </div>
            </div>
        </div>
    </section>

    <section class="values-section">
        <div class="container-custom">
            <div class="section-header">
                <h2 class="section-title">คำมั่นสัญญาจากเรา</h2>
                <p style="color: #666; font-size: 1.2rem; margin-top: 15px;">เพื่อให้คุณบูชาได้อย่างสนิทใจ</p>
            </div>

            <div class="values-grid">
                <div class="value-card">
                    <i class="fi fi-br-shield-check"></i>
                    <h3>รับประกันตลอดชีพ</h3>
                    <p>เรากล้ารับประกันพระแท้ตลอดชีพตามหลักสากล หากตรวจสอบแล้วพบว่าไม่แท้ ยินดีคืนเงินสดเต็มจำนวนทันที</p>
                </div>

                <div class="value-card">
                    <i class="fi fi-br-gem"></i>
                    <h3>คัดสวย เดิม ดูง่าย</h3>
                    <p>พระทุกองค์ในร้านผ่านการคัดสภาพมาอย่างดี ผิวเดิม ไม่มีการศัลยกรรมตกแต่ง เพื่อให้ได้คุณค่าแห่งการสะสม</p>
                </div>

                <div class="value-card">
                    <i class="fi fi-br-box-open"></i>
                    <h3>จัดส่งระดับพรีเมียม</h3>
                    <p>เราใส่ใจทุกขั้นตอนการแพ็คสินค้า ใช้วัสดุกันกระแทกอย่างดี และจัดส่งด่วนพิเศษถึงมือท่านอย่างปลอดภัย</p>
                </div>
            </div>
        </div>
    </section>

    <section class="contact-section">
        <div class="contact-container">
            <div class="contact-info">
                <h2>สนใจปล่อยเช่า / สอบถาม</h2>
                <p>
                    ยินดีให้คำปรึกษา แลกเปลี่ยนความรู้ หรือต้องการปล่อยเช่าพระเครื่อง <br>
                    สามารถเข้ามาพูดคุยที่หน้าร้าน หรือติดต่อผ่านช่องทางออนไลน์ได้ตลอด 24 ชม.
                </p>
                
                <ul class="contact-list">
                    <li>
                        <i class="fi fi-br-marker"></i>
                        <span>
                            <strong>ที่อยู่หน้าร้าน:</strong><br>
                            ชั้น 3 ห้างพันธุ์ทิพย์ งามวงศ์วาน (โซนพระเครื่อง)<br>
                            ต.บางเขน อ.เมือง จ.นนทบุรี 11000
                        </span>
                    </li>
                    <li>
                        <i class="fi fi-br-phone-call"></i>
                        <span>
                            <strong>โทรศัพท์:</strong> 089-999-9999 (คุณเค้ก)
                        </span>
                    </li>
                    <li>
                        <i class="fi fi-brands-line"></i>
                        <span>
                            <strong>Line ID:</strong> @PhaShop
                        </span>
                    </li>
                    <li>
                        <i class="fi fi-brands-facebook"></i>
                        <span>
                            <strong>Facebook:</strong> เรือนพระเครื่อง
                        </span>
                    </li>
                </ul>
            </div>

            <div class="map-box">
                <iframe 
                    src="https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d3873.801037307661!2d100.53935831527555!3d13.850937990283437!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x30e29b5c3b0d0001%3A0x40100b25de24c90!2sPantip%20Plaza%20Ngamwongwan!5e0!3m2!1sen!2sth!4v1620000000000!5m2!1sen!2sth" 
                    allowfullscreen="" 
                    loading="lazy">
                </iframe>
            </div>
        </div>
    </section>

</asp:Content>