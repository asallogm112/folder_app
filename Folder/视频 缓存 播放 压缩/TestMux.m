//
//  TestMux.m
//  Folder
//
//  Created by chen on 2021/11/3.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "TestMux.h"


//#import "avformat.h"
//#import "imgutils.h"
//#import "videotoolbox.h"

@implementation TestMux
{
//    AVFormatContext *ofmt_ctx;
//    AVCodecContext *codec_ctx;
//    AVStream *o_stream;
//    AVFrame *frame;
//    AVPacket pkt;
//    double _frame_index;
}

//- (instancetype)init
//{
//    self = [super init];
//    if (self) {
//        [self setup];
//    }
//    return self;
//}
//
//-(void)setup{
//
//    NSString *path = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject;
//
//    path = [path stringByAppendingPathComponent:@"aa.mp4"];
//
////    if ([[NSFileManager defaultManager] fileExistsAtPath:path]) {
////        [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
////
////    }else{
////        [[NSFileManager defaultManager] createFileAtPath:path contents:NULL attributes:NULL];
////    }
//
//    AVCodec *codec = avcodec_find_encoder(AV_CODEC_ID_H264);
//
//    codec_ctx = avcodec_alloc_context3(codec);
//
//    codec_ctx->width = 1920;
//    codec_ctx->height = 1080;
//    codec_ctx->framerate = (AVRational){25,1};
//    codec_ctx->time_base = (AVRational){1,25};
//    codec_ctx->bit_rate = 400 * 1024;
//    codec_ctx->pix_fmt = AV_PIX_FMT_NV12;
//    codec_ctx->gop_size = 25 *2;
//    codec_ctx->max_b_frames = 0;
//    codec_ctx->profile = FF_PROFILE_H264_HIGH;
//
//    codec_ctx->flags |= AV_CODEC_FLAG_GLOBAL_HEADER;
//
//    int ret = avcodec_open2(codec_ctx, codec, NULL);
//
//    ofmt_ctx = avformat_alloc_context();
//    ret = avformat_alloc_output_context2(&ofmt_ctx, NULL, NULL, path.UTF8String);
//
//    o_stream = avformat_new_stream(ofmt_ctx, NULL);
//
//    avcodec_parameters_from_context(o_stream->codecpar, codec_ctx);
//
//    ret = avio_open(&ofmt_ctx->pb, path.UTF8String, AVIO_FLAG_WRITE);
//
//    ret = avformat_write_header(ofmt_ctx, NULL);
//
//    NSLog(@"---- avformat_write_header: %s ---- : ",av_err2str(ret));
//
//    // <00000020 66747970 69736f6d 00000200 69736f6d 69736f32 61766331 6d703431 00000008 66726565 00000000 6d646174>
//    NSData *dd = [NSData dataWithContentsOfFile:path];
//
//    frame = av_frame_alloc();
//    frame->format = AV_PIX_FMT_YUV420P;
//
//    av_init_packet(&pkt);
//
//    int level = av_log_get_level();
//    av_log_set_level(AV_LOG_TRACE);
//    level = av_log_get_level();
//    NSLog(@"---- : %@ ---- : ",@"");
//
//}
//
//-(void)encode:(CMSampleBufferRef)sampleBuffer{
//
//    av_frame_unref(frame);
//
//    av_frame_get_buffer(frame, 0);
//
//    uint8_t *data[4] = {0};
//    int linesize[4] = {0};
//
//    CVPixelBufferRef pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer);
//    CVPixelBufferLockBaseAddress(pixelBuffer, 0);
//
//    uint8_t *y_ptr = CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 0);
//    uint8_t *uv_ptr = CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 1);
//
//    size_t y_width = CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, 0);
//    size_t uv_width = CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, 1);
//
//    size_t asa = CVPixelBufferGetBytesPerRow(pixelBuffer);
//
//    size_t tt = CVPixelBufferGetWidth(pixelBuffer);
//    size_t hh = CVPixelBufferGetHeight(pixelBuffer);
//
//    size_t t1 = CVPixelBufferGetWidthOfPlane(pixelBuffer, 0);
//
//    size_t t2 = CVPixelBufferGetWidthOfPlane(pixelBuffer, 1);
//
//    data[0] = y_ptr;
//    data[1] = uv_ptr;
//
//    linesize[0] = (int)y_width;
//    linesize[1] = (int)uv_width;
//
//    int ret = 0;
//    av_image_copy(frame->data, frame->linesize, (const uint8_t **)data, linesize, AV_PIX_FMT_NV12, frame->width, frame->height);
//
//    frame->pts = ofmt_ctx->streams[0]->time_base.den / 25;
//    ret = avcodec_send_frame(codec_ctx, frame);
//
//    NSLog(@"---- : %@ ---- : ",@"encode");
//
//    CVPixelBufferUnlockBaseAddress(pixelBuffer, 0);
//
//    _frame_index ++;
//
//    while (ret >= 0) {
//
//        ret = avcodec_receive_packet(codec_ctx, &pkt);
//        if (ret == AVERROR_EOF || ret == EAGAIN ) {
//            continue;
//        }else if (ret < 0){
//            break;
//        }
//
//        pkt.duration = ofmt_ctx->streams[0]->time_base.den / 25;
//        av_interleaved_write_frame(ofmt_ctx, &pkt);
//
//    }
////    av_packet_unref(&pkt);
////    av_frame_unref(frame);
//}
//
//-(void)finish{
//
//    NSLog(@"---- : %@ ---- : ",@"finish");
//    int ret = avcodec_send_frame(codec_ctx, NULL);
//
//    while (ret >= 0) {
//
//        int ret = avcodec_receive_packet(codec_ctx, &pkt);
//        if (ret == AVERROR_EOF || ret == EAGAIN ) {
//            break;;
//        }else if (ret < 0){
//            break;
//        }
//
//        av_interleaved_write_frame(ofmt_ctx, &pkt);
//    }
//
//    av_write_trailer(ofmt_ctx);
//
//    av_packet_unref(&pkt);
//    av_freep(&pkt);
//
//    av_frame_free(&frame);
//
//    avcodec_free_context(&codec_ctx);
//
//    avio_closep(&ofmt_ctx->pb);
//    avformat_free_context(ofmt_ctx);
//}

@end
