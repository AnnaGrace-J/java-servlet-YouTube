package model;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class VideoBean {
    private int video_id;
    private String title;
    private String description;
    private String video_file;  // File path for video
    private byte[] thumbnail;   // BLOB for thumbnail
    private int duration;
    private int channel_id;
    private int category_id;
    private int views_count;
    private int likes_count;
    private int dislikes_count;
    private int comment_count;
    private boolean is_public;
    private java.sql.Timestamp created_at;
    private boolean is_short;
}