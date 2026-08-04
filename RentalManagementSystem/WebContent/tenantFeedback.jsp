<%@ page session="true" %>
<%
// Authentication check
if (session == null || session.getAttribute("tenant_id") == null) {
    response.sendRedirect("tenantlogin.jsp");
    return;
}

int tenantId = (Integer) session.getAttribute("tenant_id");

// Parameter validation
String agreementStr = request.getParameter("agreement_id");
String ownerStr = request.getParameter("owner_id");

if (agreementStr == null || ownerStr == null) {
    out.println("<div class='error'>Invalid request parameters. Please return and try again.</div>");
    return;
}

int agreementId, ownerId;
try {
    agreementId = Integer.parseInt(agreementStr);
    ownerId = Integer.parseInt(ownerStr);
} catch (NumberFormatException e) {
    out.println("<div class='error'>Invalid parameter format.</div>");
    return;
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Submit Feedback | Tenant Portal</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
        }
        
        body {
            background-color: #f8fafc;
            color: #334155;
            line-height: 1.6;
            padding: 20px;
            min-height: 100vh;
        }
        
        .container {
            max-width: 600px;
            margin: 40px auto;
            background: white;
            border-radius: 12px;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
            overflow: hidden;
        }
        
        .header {
            background: linear-gradient(135deg, #3b82f6, #1d4ed8);
            color: white;
            padding: 24px 32px;
        }
        
        .header h1 {
            font-size: 24px;
            font-weight: 600;
            margin-bottom: 8px;
        }
        
        .header p {
            opacity: 0.9;
            font-size: 14px;
        }
        
        .content {
            padding: 32px;
        }
        
        .form-group {
            margin-bottom: 24px;
        }
        
        label {
            display: block;
            font-weight: 500;
            margin-bottom: 8px;
            color: #475569;
        }
        
        .rating-container {
            display: flex;
            gap: 8px;
            margin-top: 4px;
        }
        
        .rating-star {
            font-size: 28px;
            color: #e2e8f0;
            cursor: pointer;
            transition: color 0.2s;
        }
        
        .rating-star.active {
            color: #fbbf24;
        }
        
        select {
            width: 100%;
            padding: 12px 16px;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            font-size: 16px;
            background: white;
            color: #334155;
            margin-top: 4px;
        }
        
        textarea {
            width: 100%;
            padding: 12px 16px;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            font-size: 16px;
            resize: vertical;
            min-height: 120px;
            margin-top: 4px;
        }
        
        textarea:focus, select:focus {
            outline: none;
            border-color: #3b82f6;
            box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.1);
        }
        
        .hidden-inputs {
            display: none;
        }
        
        .button-group {
            display: flex;
            gap: 12px;
            margin-top: 32px;
            padding-top: 24px;
            border-top: 1px solid #e2e8f0;
        }
        
        .btn-submit {
            flex: 1;
            background: #3b82f6;
            color: white;
            border: none;
            padding: 14px 24px;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 500;
            cursor: pointer;
            transition: background 0.2s;
        }
        
        .btn-submit:hover {
            background: #2563eb;
        }
        
        .btn-cancel {
            background: #f1f5f9;
            color: #64748b;
            border: 1px solid #e2e8f0;
            padding: 14px 24px;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 500;
            cursor: pointer;
            text-decoration: none;
            text-align: center;
            transition: all 0.2s;
        }
        
        .btn-cancel:hover {
            background: #e2e8f0;
        }
        
        .info-note {
            background: #f0f9ff;
            border: 1px solid #bae6fd;
            border-radius: 8px;
            padding: 16px;
            margin-bottom: 24px;
            font-size: 14px;
            color: #0369a1;
        }
        
        @media (max-width: 640px) {
            .container {
                margin: 20px auto;
            }
            
            .content {
                padding: 24px;
            }
            
            .header {
                padding: 20px;
            }
            
            .button-group {
                flex-direction: column;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>Submit Feedback</h1>
            <p>Share your experience with the property owner</p>
        </div>
        
        <div class="content">
            <div class="info-note">
                Your feedback helps maintain a transparent community and assists other tenants in making informed decisions.
            </div>
            
            <form id="feedbackForm" action="TenantFeedbackServlet" method="post">
                <div class="hidden-inputs">
                    <input type="hidden" name="from_role" value="TENANT">
                    <input type="hidden" name="from_id" value="<%= tenantId %>">
                    <input type="hidden" name="to_role" value="OWNER">
                    <input type="hidden" name="to_id" value="<%= ownerId %>">
                    <input type="hidden" name="agreement_id" value="<%= agreementId %>">
                    <input type="hidden" name="rating" id="ratingInput" value="5" required>
                </div>
                
                <div class="form-group">
                    <label for="ratingSelect">Rating</label>
                    <div class="rating-container" id="ratingStars">
                     <span class="rating-star active" data-value="1">*</span>
                     <span class="rating-star active" data-value="2">*</span>
                     <span class="rating-star active" data-value="3">*</span>
                     <span class="rating-star active" data-value="4">*</span>
                     <span class="rating-star active" data-value="5">*</span>
                
                    </div>
                    <select id="ratingSelect" style="display: none;">
                        <option value="5">Excellent (5 stars)</option>
                        <option value="4">Good (4 stars)</option>
                        <option value="3">Average (3 stars)</option>
                        <option value="2">Below Average (2 stars)</option>
                        <option value="1">Poor (1 star)</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="comments">Your Comments</label>
                    <textarea 
                        id="comments" 
                        name="comments" 
                        placeholder="Please share your experience with the property owner. Be specific about communication, responsiveness, and overall professionalism..."
                        maxlength="500"></textarea>
                    <div style="text-align: right; font-size: 12px; color: #64748b; margin-top: 4px;">
                        <span id="charCount">0</span>/500 characters
                    </div>
                </div>
                
                <div class="button-group">
                    <button type="submit" class="btn-submit">Submit Feedback</button>
                    <a href="tenantdashboard.jsp" class="btn-cancel">Cancel</a>
                </div>
            </form>
        </div>
    </div>

    <script>
        // Star rating interaction
        const stars = document.querySelectorAll('.rating-star');
        const ratingInput = document.getElementById('ratingInput');
        const ratingSelect = document.getElementById('ratingSelect');
        
        stars.forEach(star => {
            star.addEventListener('click', () => {
                const value = parseInt(star.dataset.value);
                ratingInput.value = value;
                ratingSelect.value = value;
                
                // Update star display
                stars.forEach(s => {
                    const starValue = parseInt(s.dataset.value);
                    s.classList.toggle('active', starValue <= value);
                });
            });
        });
        
        // Character counter
        const textarea = document.getElementById('comments');
        const charCount = document.getElementById('charCount');
        
        textarea.addEventListener('input', () => {
            charCount.textContent = textarea.value.length;
        });
        
        // Form validation
        document.getElementById('feedbackForm').addEventListener('submit', function(e) {
            if (!ratingInput.value || ratingInput.value < 1 || ratingInput.value > 5) {
                e.preventDefault();
                alert('Please select a rating between 1 and 5 stars.');
                return;
            }
            
            if (textarea.value.trim().length < 10) {
                e.preventDefault();
                alert('Please provide more detailed comments (at least 10 characters).');
                return;
            }
        });
    </script>
</body>
</html>