package controller;

import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import repository.CategoryRepository;

@WebServlet("/categoryServlet")
public class CategoryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public CategoryServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        try {
            List<String[]> categories = CategoryRepository.getAllCategories();
            request.setAttribute("categories", categories);
            request.getRequestDispatcher("uploadVideo.jsp").forward(request, response);
        } catch (Exception e) {
            System.out.println("Category servlet error: " + e.getMessage());
            e.printStackTrace();
            request.getRequestDispatcher("uploadVideo.jsp").forward(request, response);
        }
    }
}