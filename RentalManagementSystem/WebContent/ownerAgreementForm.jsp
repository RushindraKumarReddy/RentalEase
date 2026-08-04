<%@ page import="java.sql.*, java.time.*" %>
<%
HttpSession s = request.getSession(false);
if (s == null || s.getAttribute("owner_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

int ownerId = (Integer) s.getAttribute("owner_id");
int requestId = Integer.parseInt(request.getParameter("request_id"));

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/rental_management","root","root");

    ps = con.prepareStatement(
        "SELECT pr.agreement_type, pr.tenant_id, pr.owner_id, pr.property_id, " +
        "pr.rent_amount, pr.deposit_amount, p.title, p.type " +
        "FROM property_request pr " +
        "JOIN properties p ON pr.property_id = p.property_id " +
        "WHERE pr.request_id = ?"
    );
    ps.setInt(1, requestId);
    rs = ps.executeQuery();

    if (!rs.next()) {
        out.println("<div class='error-message'>Invalid Request</div>");
        return;
    }
    
    int tenant_Id = rs.getInt("tenant_id");
    int owner_Id = rs.getInt("owner_id");
    int property_Id = rs.getInt("property_id");
    
    String agreementType = rs.getString("type");
    double rent = rs.getDouble("rent_amount");
    double deposit = rs.getDouble("deposit_amount");
    String propertyTitle = rs.getString("title");

    LocalDate startDate = LocalDate.now();
    LocalDate endDate;
    String terms;

    if ("LEASE".equalsIgnoreCase(agreementType)) {
        endDate = startDate.plusYears(1);
        terms = 
            "1. This is a LEASE agreement valid for one year.\n" +
            "2. Lease amount must be paid yearly after expiry.\n" +
            "3. Early termination may lead to deductions from advance.\n" +
            "4. Property must be returned in good condition.\n" +
            "5. Lease renewal requires owner approval.";
    } else {
        endDate = startDate.plusYears(1);
        terms = 
            "1. This is a RENT agreement with monthly payment.\n" +
            "2. Rent must be paid on or before the 5th of every month.\n" +
            "3. Advance amount is refundable after deductions.\n" +
            "4. Agreement renews every month unless terminated.\n" +
            "5. Late payment may attract penalties.";
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Rental Agreement | Rental Management</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary-color: #4361ee;
            --secondary-color: #3a0ca3;
            --success-color: #4cc9f0;
            --light-color: #f8f9fa;
            --dark-color: #212529;
            --border-color: #dee2e6;
            --shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
            --radius: 12px;
        }
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            background: linear-gradient(135deg, #f5f7fa 0%, #e4edf5 100%);
            color: var(--dark-color);
            line-height: 1.6;
            min-height: 100vh;
            padding: 20px;
        }
        
        .container {
            max-width: 800px;
            margin: 0 auto;
        }
        
        .header {
            text-align: center;
            margin-bottom: 30px;
            padding: 20px 0;
        }
        
        .header h1 {
            color: var(--secondary-color);
            font-size: 2.2rem;
            margin-bottom: 8px;
            font-weight: 700;
        }
        
        .header p {
            color: #6c757d;
            font-size: 1.1rem;
        }
        
        .card {
            background: white;
            border-radius: var(--radius);
            box-shadow: var(--shadow);
            padding: 35px;
            margin-bottom: 30px;
            border: 1px solid var(--border-color);
        }
        
        .property-info {
            background: linear-gradient(to right, #f8f9ff, #f0f4ff);
            border-left: 4px solid var(--primary-color);
            padding: 20px;
            border-radius: 8px;
            margin-bottom: 30px;
        }
        
        .property-info h3 {
            color: var(--secondary-color);
            margin-bottom: 10px;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .property-info h3 i {
            color: var(--primary-color);
        }
        
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-top: 15px;
        }
        
        .info-item {
            display: flex;
            flex-direction: column;
        }
        
        .info-label {
            font-size: 0.9rem;
            color: #6c757d;
            margin-bottom: 5px;
            font-weight: 500;
        }
        
        .info-value {
            font-size: 1.1rem;
            font-weight: 600;
            color: var(--dark-color);
        }
        
        .form-section {
            margin-bottom: 30px;
        }
        
        .form-section h3 {
            color: var(--secondary-color);
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 2px solid #f0f0f0;
            font-size: 1.4rem;
        }
        
        .form-group {
            margin-bottom: 24px;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
            color: #495057;
        }
        
        .form-control {
            width: 100%;
            padding: 14px 16px;
            border: 2px solid var(--border-color);
            border-radius: 8px;
            font-size: 1rem;
            transition: all 0.3s ease;
            background-color: white;
        }
        
        .form-control:focus {
            outline: none;
            border-color: var(--primary-color);
            box-shadow: 0 0 0 3px rgba(67, 97, 238, 0.15);
        }
        
        select.form-control {
            appearance: none;
            background-image: url("data:image/svg+xml;charset=UTF-8,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%23212529' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3e%3cpolyline points='6 9 12 15 18 9'%3e%3c/polyline%3e%3c/svg%3e");
            background-repeat: no-repeat;
            background-position: right 16px center;
            background-size: 18px;
            padding-right: 45px;
        }
        
        textarea.form-control {
            min-height: 150px;
            resize: vertical;
            font-family: inherit;
            line-height: 1.5;
        }
        
        .amount-group {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
        }
        
        .amount-card {
            background: #f8f9ff;
            border-radius: 8px;
            padding: 20px;
            border: 1px solid #e6e9ff;
        }
        
        .amount-card h4 {
            color: var(--primary-color);
            margin-bottom: 15px;
            font-size: 1.1rem;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .currency-input {
            position: relative;
        }
        
        .currency-input span {
            position: absolute;
            left: 16px;
            top: 50%;
            transform: translateY(-50%);
            font-weight: 600;
            color: #495057;
        }
        
        .currency-input input {
            padding-left: 40px;
        }
        
        .agreement-type-tag {
            display: inline-block;
            padding: 6px 16px;
            border-radius: 20px;
            font-size: 0.9rem;
            font-weight: 600;
            margin-left: 10px;
        }
        
        .tag-rent {
            background-color: #e3f2fd;
            color: #1565c0;
        }
        
        .tag-lease {
            background-color: #e8f5e9;
            color: #2e7d32;
        }
        
        .btn-submit {
            display: block;
            width: 100%;
            padding: 16px;
            background: linear-gradient(to right, var(--primary-color), var(--secondary-color));
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 1.1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-top: 20px;
            letter-spacing: 0.5px;
        }
        
        .btn-submit:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(67, 97, 238, 0.3);
        }
        
        .btn-submit:active {
            transform: translateY(0);
        }
        
        .note-box {
            background-color: #fff9e6;
            border-left: 4px solid #ffc107;
            padding: 16px;
            border-radius: 6px;
            margin-bottom: 25px;
            font-size: 0.95rem;
            color: #856404;
        }
        
        .note-box i {
            margin-right: 8px;
            color: #ffc107;
        }
        
        @media (max-width: 768px) {
            .card {
                padding: 25px 20px;
            }
            
            .header h1 {
                font-size: 1.8rem;
            }
            
            .info-grid {
                grid-template-columns: 1fr;
            }
            
            .amount-group {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1><i class="fas fa-file-contract"></i> Create Rental Agreement</h1>
            <p>Finalize the rental agreement with tenant</p>
        </div>
        
        <div class="card">
            <div class="property-info">
                <h3><i class="fas fa-home"></i> Property Details</h3>
                <div class="info-grid">
                    <div class="info-item">
                        <span class="info-label">Property Title</span>
                        <span class="info-value"><%= propertyTitle %></span>
                    </div>
                    <div class="info-item">
                        <span class="info-label">Agreement Type</span>
                        <span class="info-value">
                            <%= agreementType %>
                            <span class="agreement-type-tag <%= "LEASE".equalsIgnoreCase(agreementType) ? "tag-lease" : "tag-rent" %>">
                                <%= "LEASE".equalsIgnoreCase(agreementType) ? "Yearly Lease" : "Monthly Rent" %>
                            </span>
                        </span>
                    </div>
                    <div class="info-item">
                        <span class="info-label">Tenant ID</span>
                        <span class="info-value">TEN-<%= String.format("%04d", tenant_Id) %></span>
                    </div>
                    <div class="info-item">
                        <span class="info-label">Property ID</span>
                        <span class="info-value">PROP-<%= String.format("%04d", property_Id) %></span>
                    </div>
                </div>
            </div>
            
            <div class="note-box">
                <i class="fas fa-info-circle"></i>
                Agreement details are auto-generated based on the request type. You can modify the terms and conditions as needed.
            </div>
            
            <form action="CreateAgreementServlet" method="post">
                <input type="hidden" name="request_id" value="<%= requestId %>">
                <input type="hidden" name="tenant_Id" value="<%= tenant_Id %>">
                <input type="hidden" name="owner_Id" value="<%= owner_Id %>">
                <input type="hidden" name="property_Id" value="<%= property_Id %>">
                
                <div class="form-section">
                    <h3><i class="far fa-calendar-alt"></i> Agreement Period</h3>
                    
                    <div class="form-group">
                        <label for="agreement_type">Agreement Type</label>
                        <select class="form-control" id="agreement_type" name="agreement_type" required>
                            <option value="RENT" <%= "RENT".equalsIgnoreCase(agreementType) ? "selected" : "" %>>Rent (Monthly)</option>
                            <option value="LEASE" <%= "LEASE".equalsIgnoreCase(agreementType) ? "selected" : "" %>>Lease (Yearly)</option>
                        </select>
                    </div>
                    
                    <div class="info-grid">
                        <div class="form-group">
                            <label for="start_date">Start Date</label>
                            <input type="date" class="form-control" id="start_date" name="start_date" value="<%= startDate %>" required>
                        </div>
                        
                        <div class="form-group">
                            <label for="end_date">End Date</label>
                            <input type="date" class="form-control" id="end_date" name="end_date" value="<%= endDate %>" required>
                        </div>
                    </div>
                </div>
                
                <div class="form-section">
                    <h3><i class="fas fa-money-bill-wave"></i> Financial Details</h3>
                    
                    <div class="amount-group">
                        <% if("LEASE".equalsIgnoreCase(agreementType)){ %>
                            <div class="amount-card">
                                <h4><i class="fas fa-file-invoice-dollar"></i> Lease Amount</h4>
                                <input type="hidden" name="rent_amount" value="0">
                                <input type="hidden" name="advance_amount" value="0">
                                <div class="form-group">
                                    <label>Deposit Amount (₹)</label>
                                    <div class="currency-input">
                                        <span>₹</span>
                                        <input type="number" class="form-control" name="lease_amount" value="<%= deposit %>" step="0.01" min="0" required>
                                    </div>
                                </div>
                            </div>
                        <% } else { %>
                            <div class="amount-card">
                                <h4><i class="fas fa-calendar-day"></i> Monthly Rent</h4>
                                <div class="form-group">
                                    <label>Rent Amount (₹)</label>
                                    <div class="currency-input">
                                        <span>₹</span>
                                        <input type="number" class="form-control" name="rent_amount" value="<%= rent %>" step="0.01" min="0" required>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="amount-card">
                                <h4><i class="fas fa-shield-alt"></i> Security Deposit</h4>
                                <input type="hidden" name="lease_amount" value="0">
                                <div class="form-group">
                                    <label>Advance / Deposit (₹)</label>
                                    <div class="currency-input">
                                        <span>₹</span>
                                        <input type="number" class="form-control" name="advance_amount" value="<%= deposit %>" step="0.01" min="0" required>
                                    </div>
                                </div>
                            </div>
                        <% } %>
                    </div>
                </div>
                
                <div class="form-section">
                    <h3><i class="fas fa-gavel"></i> Terms & Conditions</h3>
                    <div class="form-group">
                        <label for="terms">Agreement Terms</label>
                        <textarea class="form-control" id="terms" name="terms" rows="7" required><%= terms %></textarea>
                        <small class="info-label">Modify the terms as per your requirements. These terms will be legally binding.</small>
                    </div>
                </div>
                
                <button type="submit" class="btn-submit">
                    <i class="fas fa-save"></i> Save & Create Agreement
                </button>
            </form>
        </div>
    </div>
    
    <script>
        // Set minimum date for start date to today
        document.getElementById('start_date').min = new Date().toISOString().split("T")[0];
        
        // Update end date based on agreement type
        document.getElementById('agreement_type').addEventListener('change', function() {
            const startDate = document.getElementById('start_date').value;
            if (!startDate) return;
            
            const start = new Date(startDate);
            const endDateField = document.getElementById('end_date');
            
            if (this.value === 'LEASE') {
                // Lease: 1 year
                start.setFullYear(start.getFullYear() + 1);
            } else {
                // Rent: 1 year (can be changed as needed)
                start.setFullYear(start.getFullYear() + 1);
            }
            
            const endDateStr = start.toISOString().split("T")[0];
            endDateField.value = endDateStr;
        });
        
        // Update end date when start date changes
        document.getElementById('start_date').addEventListener('change', function() {
            const agreementType = document.getElementById('agreement_type').value;
            const endDateField = document.getElementById('end_date');
            
            if (!this.value) return;
            
            const start = new Date(this.value);
            
            if (agreementType === 'LEASE') {
                start.setFullYear(start.getFullYear() + 1);
            } else {
                start.setFullYear(start.getFullYear() + 1);
            }
            
            const endDateStr = start.toISOString().split("T")[0];
            endDateField.value = endDateStr;
            endDateField.min = this.value;
        });
    </script>
</body>
</html>

<%
} catch (Exception e) {
    e.printStackTrace();
    out.println("<div class='error-message'>An error occurred: " + e.getMessage() + "</div>");
} finally {
    if (rs != null) try { rs.close(); } catch (SQLException e) {}
    if (ps != null) try { ps.close(); } catch (SQLException e) {}
    if (con != null) try { con.close(); } catch (SQLException e) {}
}
%>