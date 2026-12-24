//
//  VideoData.swift
//  VizbeeDemo
//
//  Copyright © Vizbee Inc. All rights reserved.
//

import Foundation

struct VideoData {
    static let videos: [Video] = [
        Video(id: "elephants",
              title: "Elephants Dream",
              subtitle: "Free HLS video",
              streamURL: "https://d2zihajmogu5jn.cloudfront.net/elephantsdream/hls/ed_hd.m3u8",
              imageURL: "https://s3.amazonaws.com/vizbee/images/demoapp/elephants_dream.jpg",
              longDescription: "Emo and Proog are two men exploring a strange industrial world of the future."),
        Video(id: "tears",
              title: "Tears of Steel",
              subtitle: "Thousands of years ago, five African tribes war over a meteorite containing the metal vibranium. One warrior ingests a heart-shaped herb affected by the metal and gains superhuman abilities, becoming the first Black Panther.",
              streamURL: "https://demo.unified-streaming.com/k8s/features/stable/video/tears-of-steel/tears-of-steel.ism/.m3u8",
              imageURL: "https://s3.amazonaws.com/vizbee/images/demoapp/20732e42e9cec9dcf99dc305cb6615e3.jpg",
              longDescription: "Tears of Steel (code-named Project Mango) is a live-action/CGI short film by producer Ton Roosendaal and director/writer Ian Hubert. The film was made using new enhancements to the visual effects capabilities of Blender, a free and open source all-in-one 3D computer graphics software package.",
              captionsURL: "https://s3.amazonaws.com/vizbee/captions/TOS-en.vtt"),
        Video(id: "akamai-live-stream",
              title: "Akamai Live Stream",
              subtitle: "Live stream subtitle",
              streamURL: "https://ireplay.tv/test/blender.m3u8",
              isLive: true,
              imageURL: "https://chiefit.me/wp-content/uploads/2018/04/Akamai-Logo835x396.jpg"),
        Video(id: "sintel",
              title: "Sintel",
              streamURL: "https://www.peach.themazzone.com/durian/movies/sintel-1280-surround.mp4",
              imageURL: "https://s3.amazonaws.com/vizbee/images/demoapp/sintel.jpg")
    ]
}
