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
public class ChannelBean {
    private int channel_id;
    private int user_id;
    private String channel_name;
    private String category;
    private byte[] profile_picture;
    private String channel_description;  // Added this field
    private int subscriber_count;
    private int video_count;
    private long total_views;
    private Timestamp created_at;
}