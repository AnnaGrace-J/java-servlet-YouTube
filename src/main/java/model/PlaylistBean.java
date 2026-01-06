package model;

import java.sql.Timestamp;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class PlaylistBean {
    private int playlist_id;
    private int channel_id;
    private String title;
    private String description;
    private boolean is_public;
    private Timestamp created_at;
    private Timestamp updated_at;
    
    // Additional fields for display
    private int video_count;
    private String channel_name;
}