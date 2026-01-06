package controller;

import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.ByteArrayInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import repository.DBConnection;
import repository.VideoRepository;

@WebServlet("/videoStreamServlet")
public class VideoStreamServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final int BUFFER_SIZE = 8192;
    private static final String UPLOAD_DIR = "C:/youtube_uploads/";
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String videoIdStr = request.getParameter("videoId");
        
        if (videoIdStr == null || videoIdStr.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Video ID is required");
            return;
        }
        
        FileInputStream fis = null;
        OutputStream os = null;
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            int videoId = Integer.parseInt(videoIdStr);
            
            // Get video file path from database
            con = DBConnection.getConnection();
            String sql = "SELECT video_file FROM videos WHERE video_id = ?";
            ps = con.prepareStatement(sql);
            ps.setInt(1, videoId);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                String filePath = rs.getString("video_file");
                if (filePath == null || filePath.isEmpty()) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND, "Video file path not found in database");
                    return;
                }
                
                // ========== DEBUG CODE GOES HERE ==========
                System.out.println("DEBUG: File path from DB: " + filePath);
                
                // Extract just the filename from the path
                String fileName = new File(filePath).getName();
                File videoFile = new File(UPLOAD_DIR + fileName);
                
                // ========== MORE DEBUG CODE ==========
                System.out.println("DEBUG: Extracted filename: " + fileName);
                System.out.println("DEBUG: UPLOAD_DIR: " + UPLOAD_DIR);
                System.out.println("DEBUG: Full path to check: " + videoFile.getAbsolutePath());
                System.out.println("DEBUG: File exists: " + videoFile.exists());
                System.out.println("DEBUG: File size: " + (videoFile.exists() ? videoFile.length() : 0) + " bytes");
                // ========== END DEBUG CODE ==========
                
                if (!videoFile.exists()) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND, "Video file not found: " + fileName);
                    return;
                }
                
                response.setContentType("video/mp4");
                response.setContentLength((int) videoFile.length());
                response.setHeader("Accept-Ranges", "bytes");
                response.setHeader("Cache-Control", "no-cache");
                response.setHeader("Content-Disposition", "inline; filename=\"" + fileName + "\"");
                // Add CORS headers for cross-origin requests
                response.setHeader("Access-Control-Allow-Origin", "*");
                response.setHeader("Access-Control-Allow-Methods", "GET, OPTIONS");
                response.setHeader("Access-Control-Allow-Headers", "Content-Type");

                // Handle byte range requests (for seeking)
                String rangeHeader = request.getHeader("Range");
                if (rangeHeader != null && rangeHeader.startsWith("bytes=")) {
                    // Parse range header
                    String range = rangeHeader.substring(6);
                    String[] ranges = range.split("-");
                    
                    long start = Long.parseLong(ranges[0]);
                    long end = videoFile.length() - 1;
                    if (ranges.length > 1 && !ranges[1].isEmpty()) {
                        end = Long.parseLong(ranges[1]);
                    }
                    
                    long contentLength = end - start + 1;
                    
                    response.setStatus(HttpServletResponse.SC_PARTIAL_CONTENT);
                    response.setContentLengthLong(contentLength);
                    response.setHeader("Content-Range", "bytes " + start + "-" + end + "/" + videoFile.length());
                    
                    // Skip to the requested position
                    fis = new FileInputStream(videoFile);
                    fis.skip(start);
                } else {
                    // Full video request
                    fis = new FileInputStream(videoFile);
                }

                os = response.getOutputStream();
                // ========== END OF HEADER SECTION ==========

                byte[] buffer = new byte[BUFFER_SIZE];
                int bytesRead;

                try {
                    while ((bytesRead = fis.read(buffer)) != -1) {
                        os.write(buffer, 0, bytesRead);
                        os.flush(); // Flush after each write for better streaming
                    }
                } catch (IOException e) {
                    // Client disconnected while streaming - this is normal
                    System.out.println("Client disconnected while streaming video " + videoId + ": " + e.getMessage());
                }
                
                // Set response headers for video streaming
                response.setContentType("video/mp4");
                response.setContentLength((int) videoFile.length());
                response.setHeader("Accept-Ranges", "bytes");
                
                // Open file stream
                fis = new FileInputStream(videoFile);
                os = response.getOutputStream();
                
                byte[] buffer1 = new byte[BUFFER_SIZE];
                int bytesRead1;
                
                try {
                    while ((bytesRead1 = fis.read(buffer1)) != -1) {
                        os.write(buffer1, 0, bytesRead1);
                    }
                } catch (IOException e) {
                    // Client disconnected while streaming - this is normal
                    System.out.println("Client disconnected while streaming video " + videoId);
                }
                
            } else {
                System.out.println("DEBUG: No video found in database with ID: " + videoId);
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Video not found with ID: " + videoId);
            }
        } catch (NumberFormatException e) {
            System.out.println("DEBUG: Invalid video ID format: " + videoIdStr);
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid video ID format");
        } catch (Exception e) {
            e.printStackTrace();
            // Check if response hasn't been committed yet
            if (!response.isCommitted()) {
                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error streaming video");
            } else {
                System.out.println("Error after response committed: " + e.getMessage());
            }
        } finally {
            // Close resources safely
            try {
                if (fis != null) {
                    try {
                        fis.close();
                    } catch (IOException e) {
                        // Ignore close errors
                    }
                }
                if (os != null) {
                    try {
                        os.close();
                    } catch (IOException e) {
                        // Ignore close errors
                    }
                }
                if (rs != null) {
                    try {
                        rs.close();
                    } catch (Exception e) {
                        // Ignore
                    }
                }
                if (ps != null) {
                    try {
                        ps.close();
                    } catch (Exception e) {
                        // Ignore
                    }
                }
                if (con != null) {
                    try {
                        con.close();
                    } catch (Exception e) {
                        // Ignore
                    }
                }
            } catch (Exception e) {
                // Ignore any errors during cleanup
            }
        }
    }
}