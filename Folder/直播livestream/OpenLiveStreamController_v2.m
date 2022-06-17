//
//  OpenLiveStreamController_v2.m
//  Folder
//
//  Created by chen on 2022/6/12.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "OpenLiveStreamController_v2.h"
#import <KSYGPUStreamerKit.h>
#import "Utils.h"
#import "UserEntity.h"

@interface OpenLiveStreamController_v2 ()

@property (nonatomic, strong) KSYGPUStreamerKit *publisher;
@property (weak, nonatomic) IBOutlet UIView *main_view;
@property (nonatomic, strong) NSURL *url;

@end

@implementation OpenLiveStreamController_v2

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self setup];
}

-(void)setup{
    
    self.publisher = [[KSYGPUStreamerKit alloc] initWithDefaultCfg];
    
    [self.publisher startPreview:self.main_view];
}

- (IBAction)switchCamera:(id)sender {
    
    [self.publisher switchCamera];
}

-(IBAction)startPlaying:(id)sender{
    
    if (self.publisher.streamerBase.streamState == KSYStreamStateIdle) {
        [self.publisher.streamerBase startStream:self.url];
    }
    if (self.publisher.streamerBase.streamState == KSYStreamStateConnected) {
        [self.publisher.streamerBase stopStream];
    }
}

-(NSURL *)url{
    
    NSString *ts = [NSString stringWithFormat:@"%.0f",[[NSDate new] timeIntervalSince1970]];
    NSString *nonce = [Utils randomStringId];
    NSString *all_params = [NSString stringWithFormat:@"ts=%@&nonce=%@&user_id=%@",ts,nonce,UserEntity.sharedUser.user_id];
    NSString *token = [Utils encrypt:all_params];
    token = [token stringByReplacingOccurrencesOfString:@"/" withString:@"0_0"];
    
    NSString *app = [Utils randomStringId:1];
    NSString *stream = [Utils randomStringId:1];
    
    NSString *tcUrl = [NSString stringWithFormat:@"%@/%@",self.host,app];
    tcUrl = [tcUrl stringByAppendingFormat:@"?ts=%@&nonce=%@&token=%@/%@",ts,nonce,token,stream];
    NSURL *url = [NSURL URLWithString:tcUrl];
    
    return url;
}
@end
