//
//  WatchLiveStreamController_v2.m
//  Folder
//
//  Created by chen on 2022/6/12.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "WatchLiveStreamController_v2.h"
#import "KSYMoviePlayerController.h"
#import "UserEntity.h"
#import "Utils.h"

@interface WatchLiveStreamController_v2 ()

@property (nonatomic, strong) KSYMoviePlayerController *player;
@end

@implementation WatchLiveStreamController_v2

- (void)viewDidLoad {
    [super viewDidLoad];
    
    UIApplication.sharedApplication.idleTimerDisabled = YES;

    KSYMoviePlayerController *player = [[KSYMoviePlayerController alloc]initWithContentURL:[self playURL]];
    self.player = player;
    
    [self.player prepareToPlay];
}

-(void)viewDidDisappear:(BOOL)animated{
    [super viewDidDisappear:animated];
    UIApplication.sharedApplication.idleTimerDisabled = NO;
}

-(NSURL *)playURL{
    NSString *ts = [NSString stringWithFormat:@"%.0f",[[NSDate new] timeIntervalSince1970]];
    NSString *nonce = [Utils randomStringId];
    NSString *all_params = [NSString stringWithFormat:@"ts=%@&nonce=%@&user_id=%@",ts,nonce,UserEntity.sharedUser.user_id];
    NSString *token = [Utils encrypt:all_params];
    token = [token stringByReplacingOccurrencesOfString:@"/" withString:@"0_0"];
    
    NSString *host = self.info_dic[@"host"];
    NSString *app = self.info_dic[@"app"];
    NSString *stream = self.info_dic[@"stream"];
    
    NSString *tcUrl = [NSString stringWithFormat:@"%@/%@",host,app];
    tcUrl = [tcUrl stringByAppendingFormat:@"?ts=%@&nonce=%@&token=%@/%@",ts,nonce,token,stream];
    
    return [NSURL URLWithString:tcUrl];
}

- (IBAction)closeVC:(id)sender {
    [self.player stop];
}

@end
