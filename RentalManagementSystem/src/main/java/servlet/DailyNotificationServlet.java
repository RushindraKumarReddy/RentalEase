package servlet;

import java.io.IOException;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/dailyNotification")
public class DailyNotificationServlet extends HttpServlet {

protected void doGet(HttpServletRequest req,HttpServletResponse resp)
throws IOException {

try{
RentLeaseNotificationJob.run();
}catch(Exception e){e.printStackTrace();}

resp.getWriter().print("Notifications sent");
}
}
