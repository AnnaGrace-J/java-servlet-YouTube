package repository;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class CategoryRepository {
    
    public static List<String[]> getAllCategories() throws ClassNotFoundException {
        List<String[]> categories = new ArrayList<>();
        Connection con = DBConnection.getConnection();
        String sql = "SELECT category_id, name FROM categories ORDER BY name";
        
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while(rs.next()) {
                String[] category = new String[2];
                category[0] = String.valueOf(rs.getInt("category_id")); // ID
                category[1] = rs.getString("name"); // Name
                categories.add(category);
            }
        } catch (SQLException e) {
            System.out.println("Get all categories error: " + e.getMessage());
            e.printStackTrace();
        }
        return categories;
    }
    
    public static String getCategoryName(int categoryId) throws ClassNotFoundException {
        String categoryName = null;
        Connection con = DBConnection.getConnection();
        String sql = "SELECT name FROM categories WHERE category_id = ?";
        
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, categoryId);
            ResultSet rs = ps.executeQuery();
            if(rs.next()) {
                categoryName = rs.getString("name");
            }
        } catch (SQLException e) {
            System.out.println("Get category name error: " + e.getMessage());
            e.printStackTrace();
        }
        return categoryName;
    }
}