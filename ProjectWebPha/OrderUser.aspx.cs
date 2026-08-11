using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.IO; // [สำคัญ] จำเป็นสำหรับการจัดการไฟล์รูปภาพ

public partial class OrderUser : System.Web.UI.Page
{
    string connStr = ConfigurationManager.ConnectionStrings["PhaCs68ConnectionString"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["UserID"] == null)
        {
            Response.Redirect("~/Account/Login.aspx");
            return;
        }

        if (!IsPostBack)
        {
            LoadCartSummary();
        }
    }

    // ===== โหลดข้อมูลตะกร้ามาแสดงผล =====
    void LoadCartSummary()
    {
        int userId = Convert.ToInt32(Session["UserID"]);

        using (SqlConnection conn = new SqlConnection(connStr))
        {
            // ดึงข้อมูลสินค้าในตะกร้า
            string sql = @"
                SELECT C.Quantity, A.price, A.name, (A.price * C.Quantity) AS TotalPrice 
                FROM Cart C
                JOIN Amulet A ON C.AmuletID = A.AmuletID
                WHERE C.UserID = @uid";

            SqlCommand cmd = new SqlCommand(sql, conn);
            cmd.Parameters.AddWithValue("@uid", userId);
            SqlDataAdapter da = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            da.Fill(dt);

            rptOrderSummary.DataSource = dt;
            rptOrderSummary.DataBind();

            // คำนวณยอดรวมสินค้า
            decimal subTotal = 0;
            int count = 0;
            foreach (DataRow row in dt.Rows)
            {
                subTotal += Convert.ToDecimal(row["TotalPrice"]);
                count++;
            }

            lblItemCount.Text = count.ToString();
            lblSubTotal.Text = subTotal.ToString("N2");

            // เรียกฟังก์ชันคำนวณยอดสุทธิ (รวมค่าส่ง)
            CalculateTotal(null, null);
        }
    }

    // ===== คำนวณยอดสุทธิ (ทำงานเมื่อกดเปลี่ยนวิธีส่ง หรือโหลดหน้าเว็บ) =====
    protected void CalculateTotal(object sender, EventArgs e)
    {
        decimal subTotal = 0;
        decimal.TryParse(lblSubTotal.Text, out subTotal);
        decimal shipping = 0;

        if (rbExpress.Checked)
        {
            shipping = 50;
            lblShippingCost.Text = "50.00";
            lblShippingCost.ForeColor = System.Drawing.Color.Black;
        }
        else
        {
            shipping = 0; // Standard Delivery ฟรี
            lblShippingCost.Text = "ฟรี";
            lblShippingCost.ForeColor = System.Drawing.Color.Green;
        }

        decimal grandTotal = subTotal + shipping;
        lblGrandTotal.Text = grandTotal.ToString("N2");
    }

    // ===== กดปุ่มยืนยันคำสั่งซื้อ (Logic ใหม่) =====
    protected void btnConfirmOrder_Click(object sender, EventArgs e)
    {
        // 1. เช็ค Login อีกครั้งเพื่อความชัวร์
        if (Session["UserID"] == null)
        {
            Response.Redirect("~/Account/Login.aspx");
            return;
        }

        int userId = Convert.ToInt32(Session["UserID"]);

        // ตัวแปรสำหรับเก็บข้อมูลการชำระเงิน
        string selectedPayment = "COD"; // ค่า Default
        string slipFileName = null;     // ชื่อไฟล์สลิป (ถ้ามี)
        string paymentStatus = "Pending"; // สถานะเริ่มต้น

        // ---------------------------------------------------
        // 2. ตรวจสอบข้อมูลก่อนบันทึก (Validation)
        // ---------------------------------------------------

        if (rbCreditCard.Checked)
        {
            selectedPayment = "Credit Card";
            paymentStatus = "Paid"; // สมมติว่าตัดบัตรผ่านแล้ว

            // เช็คว่ากรอกข้อมูลบัตรครบไหม
            if (string.IsNullOrWhiteSpace(txtCardNo.Text) || string.IsNullOrWhiteSpace(txtCardName.Text))
            {
                ClientScript.RegisterStartupScript(this.GetType(), "Alert", "alert('กรุณากรอกข้อมูลบัตรเครดิตให้ครบถ้วน'); togglePayment('credit');", true);
                return;
            }
        }
        else if (rbPromptPay.Checked)
        {
            selectedPayment = "PromptPay";
            paymentStatus = "Waiting Verify"; // รอแอดมินตรวจสอบ

            // เช็คว่าแนบไฟล์มาหรือยัง
            if (!fuSlip.HasFile)
            {
                ClientScript.RegisterStartupScript(this.GetType(), "Alert", "alert('กรุณาแนบสลิปการโอนเงิน'); togglePayment('promptpay');", true);
                return;
            }

            // บันทึกไฟล์รูปภาพ
            try
            {
                string ext = Path.GetExtension(fuSlip.FileName).ToLower();
                if (ext == ".jpg" || ext == ".png" || ext == ".jpeg")
                {
                    // ตั้งชื่อไฟล์: Slip_YYYYMMDDHHMMSS_UserID.jpg
                    slipFileName = $"Slip_{DateTime.Now:yyyyMMddHHmmss}_{userId}{ext}";
                    string savePath = Server.MapPath("~/Slips/"); // ต้องมีโฟลเดอร์ Slips ในโปรเจกต์

                    // สร้างโฟลเดอร์ถ้ายังไม่มี
                    if (!Directory.Exists(savePath)) Directory.CreateDirectory(savePath);

                    fuSlip.SaveAs(Path.Combine(savePath, slipFileName));
                }
                else
                {
                    ClientScript.RegisterStartupScript(this.GetType(), "Alert", "alert('ไฟล์สลิปต้องเป็นรูปภาพ .jpg หรือ .png เท่านั้น');", true);
                    return;
                }
            }
            catch (Exception ex)
            {
                ClientScript.RegisterStartupScript(this.GetType(), "Error", $"alert('เกิดปัญหาในการอัปโหลดรูป: {ex.Message}');", true);
                return;
            }
        }
        else // rbCOD.Checked
        {
            selectedPayment = "COD";
            paymentStatus = "Pending";
        }

        // ---------------------------------------------------
        // 3. เริ่ม Transaction บันทึกลงฐานข้อมูล
        // ---------------------------------------------------
        int newOrderId = 0;

        using (SqlConnection conn = new SqlConnection(connStr))
        {
            conn.Open();
            SqlTransaction tran = conn.BeginTransaction();

            try
            {
                // STEP 0: เช็คสต็อก (ป้องกันสินค้าหมดขณะกด)
                string checkStockSql = @"SELECT COUNT(*) FROM Cart C JOIN Amulet A WITH (UPDLOCK) ON C.AmuletID = A.AmuletID WHERE C.UserID = @UserID AND C.Quantity > A.StockQuantity";
                SqlCommand cmdCheck = new SqlCommand(checkStockSql, conn, tran);
                cmdCheck.Parameters.AddWithValue("@UserID", userId);
                int outOfStockItems = (int)cmdCheck.ExecuteScalar();

                if (outOfStockItems > 0)
                {
                    tran.Rollback();
                    ClientScript.RegisterStartupScript(this.GetType(), "StockAlert", "alert('สินค้าบางรายการหมดสต็อก หรือมีจำนวนไม่พอ!');", true);
                    return;
                }

                // ตัดสต็อกสินค้า
                string updateStockSql = @"UPDATE A SET A.StockQuantity = A.StockQuantity - C.Quantity FROM Amulet A JOIN Cart C ON A.AmuletID = C.AmuletID WHERE C.UserID = @UserID";
                SqlCommand cmdUpdateStock = new SqlCommand(updateStockSql, conn, tran);
                cmdUpdateStock.Parameters.AddWithValue("@UserID", userId);
                cmdUpdateStock.ExecuteNonQuery();

                // STEP 1: Insert Address (ที่อยู่จัดส่ง)
                string fullName = txtFirstName.Text.Trim() + " " + txtLastName.Text.Trim();
                string insertAddrSql = @"INSERT INTO dbo.ShippingAddress (userid, receivename, phone, district, province, postalcode) OUTPUT INSERTED.addressid VALUES (@UserID, @ReceiveName, @Phone, @District, @Province, @PostalCode)";
                SqlCommand cmdAddr = new SqlCommand(insertAddrSql, conn, tran);
                cmdAddr.Parameters.AddWithValue("@UserID", userId);
                cmdAddr.Parameters.AddWithValue("@ReceiveName", fullName);
                cmdAddr.Parameters.AddWithValue("@Phone", txtPhone.Text);
                cmdAddr.Parameters.AddWithValue("@District", txtAddress.Text);
                cmdAddr.Parameters.AddWithValue("@Province", txtProvince.Text);
                cmdAddr.Parameters.AddWithValue("@PostalCode", txtZipCode.Text);
                int newAddressID = (int)cmdAddr.ExecuteScalar();

                // STEP 2: Insert Order (คำสั่งซื้อ)
                string insertOrderSql = @"INSERT INTO dbo.[Order] (userid, orderdate, totalprice, orderstatus, Address, PaymentMethod) OUTPUT INSERTED.orderid VALUES (@UserID, GETDATE(), @Total, @Status, @AddressID, @PaymentMethod)";
                SqlCommand cmdOrder = new SqlCommand(insertOrderSql, conn, tran);
                cmdOrder.Parameters.AddWithValue("@UserID", userId);
                cmdOrder.Parameters.AddWithValue("@Total", decimal.Parse(lblGrandTotal.Text));
                cmdOrder.Parameters.AddWithValue("@Status", paymentStatus); // ใช้สถานะตามการจ่ายเงิน
                cmdOrder.Parameters.AddWithValue("@AddressID", newAddressID);
                cmdOrder.Parameters.AddWithValue("@PaymentMethod", selectedPayment);
                newOrderId = (int)cmdOrder.ExecuteScalar();

                // STEP 3: Insert OrderDetail (รายละเอียดสินค้า)
                string insertDetailSql = @"INSERT INTO dbo.OrderDetail (orderid, amuletid, quantity, unitprice, subtotal) SELECT @OrderId, C.AmuletID, C.Quantity, A.price, (C.Quantity * A.price) FROM Cart C JOIN Amulet A ON C.AmuletID = A.AmuletID WHERE C.UserID = @UserID";
                SqlCommand cmdDetail = new SqlCommand(insertDetailSql, conn, tran);
                cmdDetail.Parameters.AddWithValue("@OrderId", newOrderId);
                cmdDetail.Parameters.AddWithValue("@UserID", userId);
                cmdDetail.ExecuteNonQuery();

                // STEP 4: Insert Payment Table
                // แก้ไขชื่อคอลัมน์ slip_image -> SlipImage ให้ตรงกับ Database
                string insertPaySql = @"INSERT INTO dbo.Payment (paymentdate, paymentmethod, paymentstatus, orderid, SlipImage) 
                                        VALUES (GETDATE(), @Method, @Status, @OrderID, @SlipPath)";

                SqlCommand cmdPay = new SqlCommand(insertPaySql, conn, tran);
                cmdPay.Parameters.AddWithValue("@Method", selectedPayment);
                cmdPay.Parameters.AddWithValue("@Status", paymentStatus);
                cmdPay.Parameters.AddWithValue("@OrderID", newOrderId);

                if (slipFileName != null)
                {
                    // บันทึก path ของไฟล์
                    cmdPay.Parameters.AddWithValue("@SlipPath", "~/Slips/" + slipFileName);
                }
                else
                {
                    cmdPay.Parameters.AddWithValue("@SlipPath", DBNull.Value);
                }

                // สั่งทำงาน (ถ้า Error ให้มันฟ้องออกมาเลย ไม่ต้องดัก catch เงียบๆ)
                cmdPay.ExecuteNonQuery();

                // STEP 5: Delete Cart (ลบตะกร้า)
                string deleteCartSql = "DELETE FROM Cart WHERE UserID = @UserID";
                SqlCommand cmdDelCart = new SqlCommand(deleteCartSql, conn, tran);
                cmdDelCart.Parameters.AddWithValue("@UserID", userId);
                cmdDelCart.ExecuteNonQuery();

                // ยืนยัน Transaction
                tran.Commit();
            }
            catch (Exception ex)
            {
                try { tran.Rollback(); } catch { }

                // ลบไฟล์สลิปทิ้งถ้า Database บันทึกไม่สำเร็จ (Clean up)
                if (slipFileName != null)
                {
                    try { File.Delete(Server.MapPath("~/Slips/" + slipFileName)); } catch { }
                }

                string script = $"alert('เกิดข้อผิดพลาดในการบันทึกข้อมูล: {ex.Message}');";
                ClientScript.RegisterStartupScript(this.GetType(), "ErrorAlert", script, true);
                return;
            }
        }

        // 4. เปลี่ยนหน้าเมื่อสำเร็จ
        if (newOrderId > 0)
        {
            Response.Redirect($"OrderSuccess.aspx?id={newOrderId}&method={selectedPayment}");
        }
    }
}