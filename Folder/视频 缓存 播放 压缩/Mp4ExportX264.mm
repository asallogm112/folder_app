//
//  Mp4Export.m
//  Folder
//
//  Created by chen on 2021/9/29.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "Mp4ExportX264.h"

//#import "avcodec.h"
//#import "avformat.h"
//#import "avdevice.h"
//#import "avutil.h"
//#import "imgutils.h"
//#import "swscale.h"
//#import "swresample.h"
//
//#import "x264.h"

#import <CoreMedia/CoreMedia.h>

@interface Mp4ExportX264 ()
{
//    x264_t         *handler;
//    x264_param_t   *param;
//    x264_picture_t *pic_in;
//    x264_picture_t *pic_out;
//
//    x264_nal_t     *p_nal;
    int            i_nal;
}

@end

@implementation Mp4ExportX264

-(instancetype)init{
    self = [super init];
    
    if (self) {
//        [self init_defaults];
    }
    return self;
}

//-(void)init_defaults{
//    
//    param = (x264_param_t *)malloc(sizeof(x264_param_t));
//    x264_param_default_preset(param, "0", "zerolatency");
//    
//    param->i_width = 1920;
//    param->i_height = 1080;
//    param->i_csp = X264_CSP_I420;
//    
//    
//    handler = x264_encoder_open_164(param);
//    
//    x264_encoder_encode(handler, &p_nal, &i_nal, pic_in, pic_out);
//}
//
//-(void)encodeToH264:(CMSampleBufferRef)sampleBuffer{
//    CMSampleBufferGetTotalSampleSize(sampleBuffer);
//    
//    CVImageBufferRef pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer);
//    
//    CVPixelBufferLockBaseAddress(pixelBuffer, 0);
//    
//    size_t count = CVPixelBufferGetPlaneCount(pixelBuffer);
//    
//    UInt8 *pY = (UInt8 *)CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 0);
//    UInt8 *pUV = (UInt8 *)CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 1);
//    
//    size_t width = CVPixelBufferGetWidth(pixelBuffer);
//    size_t height = CVPixelBufferGetHeight(pixelBuffer);
//    
//    size_t bytes_Y = CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, 0);
//    size_t bytes_UV = CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, 1);
//    
//    
//    CVPixelBufferUnlockBaseAddress(pixelBuffer, 0);
//    
//}

@end
