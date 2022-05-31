//
//  Mp4ExportFF.m
//  Folder
//
//  Created by chen on 2021/10/24.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "Mp4ExportFF.h"
//#include "avcodec.h"
//#include "avformat.h"

@implementation Mp4ExportFF

//-(void)remux:(NSURL *)url{
//
//    av_register_all();
//    avcodec_register_all();
//
//    int ret = 0;
//
//    NSString *in_filename = [NSBundle.mainBundle pathForResource:@"qq.mp4" ofType:nil];
//
//    in_filename = url.path;
//
//    NSString *out_filename = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject;
//
//    out_filename = [out_filename stringByAppendingPathComponent:@"aa.mp4"];
//
//    AVFormatContext *ifmt_ctx = NULL;
//
//    avformat_open_input(&ifmt_ctx, in_filename.UTF8String, NULL, NULL);
//
//    ret = avformat_find_stream_info(ifmt_ctx, NULL);
//
//    AVFormatContext *ofmt_ctx = NULL;
//
//    avformat_alloc_output_context2(&ofmt_ctx, NULL, NULL, out_filename.UTF8String);
//
//    int stream_index = 0;
//    int *stream_mapping = malloc(2);
//
//    int video_index = 0;
//    int audio_index = 0;
//
//    AVCodec *codec = NULL;
//    av_find_best_stream(ifmt_ctx, AVMEDIA_TYPE_VIDEO, -1, -1, &codec, 0);
//
//
//    for (int i = 0; i < ifmt_ctx->nb_streams; i++) {
//
//        AVStream *in_stream = ifmt_ctx->streams[i];
//        enum AVMediaType type = in_stream->codecpar->codec_type;
//
//        if (type != AVMEDIA_TYPE_AUDIO && type != AVMEDIA_TYPE_VIDEO)
//        {
//            continue;
//        }
//        //new out stream
//        AVStream *out_stream = avformat_new_stream(ofmt_ctx, NULL);
//        avcodec_parameters_copy(out_stream->codecpar, in_stream->codecpar);
//        out_stream->time_base = in_stream->time_base;
//        out_stream->avg_frame_rate = (AVRational){30,1};
//        av_dict_copy(&out_stream->metadata, in_stream->metadata, 0);
//
//        stream_mapping[i] = stream_index++;
//        if (type == AVMEDIA_TYPE_VIDEO) {
//            video_index = i;
//        }else{
//            audio_index = i;
//        }
//    }
//
//    AVPacket pkt = {0};
//
//    ret = avio_open(&ofmt_ctx->pb, out_filename.UTF8String, AVIO_FLAG_WRITE);
//
//    ret = avformat_write_header(ofmt_ctx, NULL);
//
//    while (av_read_frame(ifmt_ctx, &pkt) >= 0) {
//
//        AVStream *in_stream, *out_stream;
//
//        int stream_index = pkt.stream_index;
//
//        if (stream_index != audio_index && stream_index != video_index) {
//            continue;
//        }
//
//        in_stream  = ifmt_ctx->streams[stream_index];
//        out_stream = ofmt_ctx->streams[stream_mapping[stream_index]];
//
//        av_packet_rescale_ts(&pkt, in_stream->time_base, out_stream->time_base);
//        ret = av_interleaved_write_frame(ofmt_ctx, &pkt);
//
//        av_packet_unref(&pkt);
//    }
//    av_write_trailer(ofmt_ctx);
//}
//
//-(void)init_input{
//
//
//}
@end
