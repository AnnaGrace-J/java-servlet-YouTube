package model;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class HistoryBean {
    private int history_id;
    private int user_id;
    private int video_id;
    private java.sql.Timestamp watched_at;
    private int progress_seconds;
    
    // Additional fields for display
    private String video_title;
    private String channel_name;
    private String thumbnail;
    private int duration;
    private int views_count;
}