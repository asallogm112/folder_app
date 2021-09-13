//
//  VideoExport.h
//  Folder
//
//  Created by chen on 2020/7/9.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>

NS_ASSUME_NONNULL_BEGIN

//    URL = [NSURL URLWithString:@"https://folder-app.oss-cn-shanghai.aliyuncs.com/im/ff707f801f2199cc9a51db16f1096bb6/1620985116_1657325189.mp4"];

//    URL = [NSURL URLWithString:@"https://av.searchs.cn/spvf/product/589/25769885589/4/3990/25769803990/25769803990.mp4"];//goods detail
//
//    URL = [NSURL URLWithString:@"https://av.searchs.cn/tpvf/20210721/4838/1626859838/f8b0f401df9b40d1b39a25e76e03ed80/f8b0f401df9b40d1b39a25e76e03ed80.mp4"]; //京东 demo

//    URL = [NSURL URLWithString:@"https://vd2.bdstatic.com/mda-mh642sq2b5sf7xvk/cae_h264/1628305273586387746/mda-mh642sq2b5sf7xvk.mp4?v_from_s=hkapp-haokan-nanjing&auth_key=1629338951-0-0-44651d4f32bb8113c8776c22dda69f9e&bcevod_channel=searchbox_feed&pd=1&pt=3&abtest=3000185_2"];// 好看视频 30s

//    URL = [NSURL URLWithString:@"v26-web.douyinvod.com/2af93b70ffc5ac7193d76ad8ba6f9745/6108d78d/video/tos/cn/tos-cn-ve-15/7ed63dad8ae744c7b265202435849ebd/?a=6383&br=557&bt=557&cd=0%7C0%7C0&ch=26&cr=0&cs=0&dr=0&ds=3&er=&ft=0J.120FFckag3&l=021627965552464fdbddc0100fff0030ad22c1e000001d704bf4a&lr=all&mime_type=video_mp4&net=0&pl=0&qs=0&rc=ajNybTc6ZjllNzMzNGkzM0ApaTRmZTg7aGQ3Nzs5NzZpOmdqaW9ocjRfbjFgLS1kLTBzczVfXzEwLzItNjYyMl4wL2E6Yw%3D%3D&vl=&vr="]; //开会 4:30s
    
//led
//    URL = [NSURL URLWithString:@"https://folder-app.oss-cn-shanghai.aliyuncs.com/im/ff707f801f2199cc9a51db16f1096bb6/1620985116_1657325189.mp4"];

@interface VideoExport : NSObject

+ (instancetype)exportVideoWithURL:(NSURL *)videoURL completion:(void (^)(NSData *encodedData))completion;

@end

NS_ASSUME_NONNULL_END
