package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import model.UserBean;
import repository.UserRepository;

/**
 * Servlet implementation class SignUpServlet
 */
@WebServlet("/signUpServlet")
public class SignUpServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
       
    /**
     * @see HttpServlet#HttpServlet()
     */
    public SignUpServlet() {
        super();
        // TODO Auto-generated constructor stub
    }

	/**
	 * @see HttpServlet#doGet(HttpServletRequest request, HttpServletResponse response)
	 */
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		request.getRequestDispatcher("signup.jsp").forward(request, response);
	}

	/**
	 * @see HttpServlet#doPost(HttpServletRequest request, HttpServletResponse response)
	 */
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		
		String name = request.getParameter("name");
		String email = request.getParameter("email");
		String password = request.getParameter("password");
		String confirmPassword = request.getParameter("confirmPassword");
		
		try {
			if(name == null || email == null || password == null || confirmPassword == null  || name.trim().isEmpty() || email.trim().isEmpty() || password.trim().isEmpty() || confirmPassword.trim().isEmpty()) {
				request.setAttribute("errorMessage", "All fields are required" );
				request.getRequestDispatcher("signup.jsp").forward(request, response);
				return;
		}
		if(!UserRepository.validatePassword(password)) {
			request.setAttribute("errorMessage", "Password must contain at least one uppercase letter, one lowercase letter, one digit, one special character, and be 6-24 characters long" );
			request.getRequestDispatcher("signup.jsp").forward(request, response);
			return;
		}
		if(UserRepository.isEmailExists(email)) {
			request.setAttribute("errorMessage", "Email already exists");
			request.getRequestDispatcher("signup.jsp").forward(request, response);
			return;
		}
		
		if(UserRepository.isUsernameExists(name)) {
			request.setAttribute("errorMessage", "Username already exists");
			request.getRequestDispatcher("signup.jsp");
			return;
		}
		UserBean user = new UserBean();
		user.setUsername(name);
		user.setEmail(email);
		user.setPassword(password);
		int row = UserRepository.saveUser(user);
		
		if(row>0) {
			System.out.println("User registered successfully: " + email);
			response.sendRedirect(request.getContextPath() + "/signInServlet");
		}else {
			request.setAttribute("errorMessage","Registration failed. Please try again.");
			request.getRequestDispatcher("signup.jsp").forward(request, response);
		}
	}catch(ClassNotFoundException e) {
		System.out.println("Database connection error " + e.getMessage());
		request.setAttribute("errorMessage", "Database erroror.Please Try again");
		request.getRequestDispatcher("signup.jsp").forward(request, response);
		e.printStackTrace();
	}
	}
}
