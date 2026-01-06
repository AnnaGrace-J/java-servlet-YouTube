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
public class PlaylistItemBean {
    private int item_id;
    private int playlist_id;
    private int video_id;
    private int position;
    private Timestamp added_at;
    
    // Additional fields for display
    private String video_title;
    private String thumbnail;
    private int duration;
    private String channel_name;
    private int views_count;
}