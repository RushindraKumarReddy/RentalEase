<%@ page session="true" %>
<%
if (session == null || session.getAttribute("owner_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

int ownerId = (Integer) session.getAttribute("owner_id");
int agreementId = Integer.parseInt(request.getParameter("agreement_id"));
int tenantId = Integer.parseInt(request.getParameter("tenant_id"));
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Rate Tenant | Rental Management</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary-color: #4361ee;
            --secondary-color: #3a0ca3;
            --success-color: #4cc9f0;
            --warning-color: #f8961e;
            --light-color: #f8f9fa;
            --dark-color: #212529;
            --border-color: #dee2e6;
            --shadow: 0 8px 24px rgba(0, 0, 0, 0.12);
            --radius: 16px;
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
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }
        
        .container {
            max-width: 500px;
            width: 100%;
            animation: fadeIn 0.5s ease-out;
        }
        
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        .header {
            text-align: center;
            margin-bottom: 30px;
        }
        
        .header h1 {
            color: var(--secondary-color);
            font-size: 2rem;
            margin-bottom: 8px;
            font-weight: 700;
        }
        
        .header p {
            color: #6c757d;
            font-size: 1rem;
        }
        
        .card {
            background: white;
            border-radius: var(--radius);
            box-shadow: var(--shadow);
            padding: 40px;
            border: 1px solid var(--border-color);
            position: relative;
            overflow: hidden;
        }
        
        .card:before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(to right, var(--primary-color), var(--secondary-color));
        }
        
        .card-header {
            display: flex;
            align-items: center;
            gap: 15px;
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 2px solid #f0f0f0;
        }
        
        .card-header i {
            font-size: 2rem;
            color: var(--primary-color);
            background: linear-gradient(135deg, #4361ee, #3a0ca3);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }
        
        .card-header h2 {
            color: var(--dark-color);
            font-size: 1.5rem;
            font-weight: 700;
        }
        
        .form-group {
            margin-bottom: 25px;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 10px;
            font-weight: 600;
            color: #495057;
            font-size: 1rem;
        }
        
        .rating-container {
            margin-bottom: 30px;
        }
        
        .rating-label {
            display: block;
            margin-bottom: 12px;
            font-weight: 600;
            color: #495057;
            font-size: 1rem;
        }
        
        .star-rating {
            display: flex;
            justify-content: center;
            gap: 8px;
            margin-bottom: 10px;
        }
        
        .star-rating input {
            display: none;
        }
        
        .star-rating label {
            font-size: 2.5rem;
            color: #ddd;
            cursor: pointer;
            transition: color 0.3s, transform 0.2s;
        }
        
        .star-rating label:hover {
            color: #ffc107;
            transform: scale(1.1);
        }
        
        .star-rating input:checked ~ label,
        .star-rating input:checked + label ~ label {
            color: #ddd;
        }
        
        .star-rating label:hover ~ label {
            color: #ddd;
        }
        
        .star-rating input:checked + label {
            color: #ffc107;
        }
        
        .rating-value {
            text-align: center;
            font-size: 1.1rem;
            color: #666;
            margin-top: 10px;
            font-weight: 600;
        }
        
        .rating-text {
            text-align: center;
            font-size: 0.9rem;
            color: #888;
            margin-top: 5px;
        }
        
        .select-rating {
            width: 100%;
            padding: 14px 16px;
            border: 2px solid var(--border-color);
            border-radius: 8px;
            font-size: 1rem;
            background-color: white;
            transition: all 0.3s ease;
            appearance: none;
            background-image: url("data:image/svg+xml;charset=UTF-8,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%23212529' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3e%3cpolyline points='6 9 12 15 18 9'%3e%3c/polyline%3e%3c/svg%3e");
            background-repeat: no-repeat;
            background-position: right 16px center;
            background-size: 18px;
            padding-right: 45px;
        }
        
        .select-rating:focus {
            outline: none;
            border-color: var(--primary-color);
            box-shadow: 0 0 0 3px rgba(67, 97, 238, 0.15);
        }
        
        .textarea-container {
            position: relative;
        }
        
        .form-control {
            width: 100%;
            padding: 14px 16px;
            border: 2px solid var(--border-color);
            border-radius: 8px;
            font-size: 1rem;
            transition: all 0.3s ease;
            background-color: white;
            font-family: inherit;
            resize: vertical;
            min-height: 120px;
        }
        
        .form-control:focus {
            outline: none;
            border-color: var(--primary-color);
            box-shadow: 0 0 0 3px rgba(67, 97, 238, 0.15);
        }
        
        .char-count {
            position: absolute;
            bottom: 10px;
            right: 15px;
            font-size: 0.85rem;
            color: #888;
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
            margin-top: 30px;
            letter-spacing: 0.5px;
        }
        
        .btn-submit:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(67, 97, 238, 0.3);
        }
        
        .btn-submit:active {
            transform: translateY(0);
        }
        
        .btn-submit i {
            margin-right: 10px;
        }
        
        .agreement-info {
            background: #f8f9ff;
            border-radius: 8px;
            padding: 15px;
            margin-bottom: 25px;
            border-left: 4px solid var(--primary-color);
        }
        
        .agreement-info p {
            margin: 5px 0;
            font-size: 0.9rem;
            color: #555;
        }
        
        .agreement-info strong {
            color: var(--dark-color);
        }
        
        .note {
            background-color: #fff9e6;
            border-left: 4px solid #ffc107;
            padding: 12px 15px;
            border-radius: 6px;
            margin-top: 20px;
            font-size: 0.85rem;
            color: #856404;
        }
        
        .note i {
            margin-right: 8px;
            color: #ffc107;
        }
        
        @media (max-width: 576px) {
            .card {
                padding: 30px 20px;
            }
            
            .header h1 {
                font-size: 1.6rem;
            }
            
            .card-header h2 {
                font-size: 1.3rem;
            }
            
            .star-rating label {
                font-size: 2rem;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1><i class="fas fa-star"></i> Tenant Feedback</h1>
            <p>Share your experience with the tenant</p>
        </div>
        
        <div class="card">
            <div class="card-header">
                <i class="fas fa-comment-dots"></i>
                <h2>Rate Your Tenant</h2>
            </div>
            
            <div class="agreement-info">
                <p><strong>Agreement ID:</strong> #<%= String.format("%06d", agreementId) %></p>
                <p><strong>Tenant ID:</strong> T<%= String.format("%04d", tenantId) %></p>
            </div>
            
            <form action="OwnerFeedbackServlet" method="post">
                <input type="hidden" name="from_role" value="OWNER">
                <input type="hidden" name="from_id" value="<%= ownerId %>">
                <input type="hidden" name="to_role" value="TENANT">
                <input type="hidden" name="to_id" value="<%= tenantId %>">
                <input type="hidden" name="agreement_id" value="<%= agreementId %>">
                
                <div class="rating-container">
                    <label class="rating-label">Overall Rating</label>
                    <div class="star-rating" id="starRating">
                        <input type="radio" id="star5" name="rating" value="5">
                        <label for="star5"> *</label>
                        
                        <input type="radio" id="star4" name="rating" value="4">
                        <label for="star4"> *</label>
                        
                        <input type="radio" id="star3" name="rating" value="3">
                        <label for="star3"> *</label>
                        
                        <input type="radio" id="star2" name="rating" value="2">
                        <label for="star2"> *</label>
                        
                        <input type="radio" id="star1" name="rating" value="1">
                        <label for="star1"> *</label>
                    </div>
                    
                    <div class="rating-value" id="ratingValue">Select a rating</div>
                    <div class="rating-text" id="ratingText">Click on a star to rate</div>
                </div>
                
                <div class="form-group">
                    <label for="ratingSelect">Or select a rating:</label>
                    <select class="select-rating" id="ratingSelect" name="rating" required>
                        <option value="">Select Rating</option>
                        <option value="5">***** - Excellent</option>
                        <option value="4">**** - Very Good</option>
                        <option value="3">*** - Good</option>
                        <option value="2">** - Fair</option>
                        <option value="1">* - Poor</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="comments">Comments <small>(Optional)</small></label>
                    <div class="textarea-container">
                        <textarea 
                            class="form-control" 
                            id="comments" 
                            name="comments" 
                            rows="5" 
                            placeholder="Share your experience with this tenant. What did they do well? Any areas for improvement? This feedback will help other owners make informed decisions."
                            maxlength="500"></textarea>
                        <div class="char-count" id="charCount">0/500</div>
                    </div>
                </div>
                
                <div class="note">
                    <i class="fas fa-info-circle"></i>
                    Your feedback is confidential and will help maintain a transparent rental community.
                </div>
                
                <button type="submit" class="btn-submit">
                    <i class="fas fa-paper-plane"></i> Submit Feedback
                </button>
            </form>
        </div>
    </div>
    
    <script>
        // Star rating interaction
        const starInputs = document.querySelectorAll('.star-rating input');
        const ratingValue = document.getElementById('ratingValue');
        const ratingText = document.getElementById('ratingText');
        const ratingSelect = document.getElementById('ratingSelect');
        const commentsTextarea = document.getElementById('comments');
        const charCount = document.getElementById('charCount');
        
        const ratingDescriptions = {
            1: "Poor - Significant issues",
            2: "Fair - Needs improvement",
            3: "Good - Met expectations",
            4: "Very Good - Exceeded expectations",
            5: "Excellent - Outstanding performance"
        };
        
        // Update star rating display
        starInputs.forEach(input => {
            input.addEventListener('change', function() {
                const value = this.value;
                ratingValue.textContent = `${value} / 5`;
                ratingText.textContent = ratingDescriptions[value];
                ratingSelect.value = value;
            });
            
            // Add hover effect
            input.addEventListener('mouseover', function() {
                const value = this.value;
                ratingValue.textContent = `${value} / 5`;
                ratingText.textContent = ratingDescriptions[value];
            });
        });
        
        // Update select change to affect stars
        ratingSelect.addEventListener('change', function() {
            const value = this.value;
            if (value) {
                // Check corresponding star
                document.getElementById(`star${value}`).checked = true;
                ratingValue.textContent = `${value} / 5`;
                ratingText.textContent = ratingDescriptions[value];
            } else {
                // Uncheck all stars
                starInputs.forEach(input => input.checked = false);
                ratingValue.textContent = "Select a rating";
                ratingText.textContent = "Click on a star to rate";
            }
        });
        
        // Character count for comments
        commentsTextarea.addEventListener('input', function() {
            const length = this.value.length;
            charCount.textContent = `${length}/500`;
            
            if (length > 450) {
                charCount.style.color = '#dc3545';
            } else if (length > 400) {
                charCount.style.color = '#ffc107';
            } else {
                charCount.style.color = '#888';
            }
        });
        
        // Initialize character count
        commentsTextarea.dispatchEvent(new Event('input'));
        
        // Form validation
        document.querySelector('form').addEventListener('submit', function(e) {
            const rating = document.querySelector('input[name="rating"]:checked') || ratingSelect.value;
            
            if (!rating) {
                e.preventDefault();
                alert('Please select a rating before submitting.');
                ratingSelect.focus();
            }
        });
    </script>
</body>
</html>