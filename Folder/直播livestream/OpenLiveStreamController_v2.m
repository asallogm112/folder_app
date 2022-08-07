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
#import "Toast.h"
#import "Photos/Photos.h"
#import "LiveStreamClearPanelCell.h"
#import "LiveStreamChatPanelCell.h"


@interface OpenLiveStreamController_v2 ()

@property (nonatomic, strong) KSYGPUStreamerKit *publisher;
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (weak, nonatomic) IBOutlet UIView *main_view;
@property (weak, nonatomic) IBOutlet UIView *auth_view;
@property (weak, nonatomic) IBOutlet UIButton *camera_btn;
@property (weak, nonatomic) IBOutlet UIButton *mic_btn;

@end

@implementation OpenLiveStreamController_v2

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.host = @"rtmp://1.15.178.239:1935";
//    self.host = @"rtmp://192.168.0.101:1935";
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"LiveStreamChatPanelCell" bundle:nil] forCellWithReuseIdentifier:@"LiveStreamChatPanelCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"LiveStreamClearPanelCell" bundle:nil] forCellWithReuseIdentifier:@"LiveStreamClearPanelCell"];
    
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc]init];
    layout.itemSize = UIScreen.mainScreen.bounds.size;
    layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    layout.minimumLineSpacing = 0;
    layout.minimumInteritemSpacing = 0;
    self.collectionview.collectionViewLayout = layout;
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    [self authorize];
}

-(void)authorize{
    
    AVAuthorizationStatus video = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    
    if (video == AVAuthorizationStatusAuthorized) {
        self.camera_btn.enabled = NO;
        [self.camera_btn setTitleColor:[UIColor darkGrayColor] forState:(UIControlStateNormal)];
    }else{
        self.camera_btn.enabled = YES;
        [self.camera_btn setTitleColor:[UIColor whiteColor] forState:(UIControlStateNormal)];
    }
    
    AVAuthorizationStatus audio = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio];
    
    if (audio == AVAuthorizationStatusAuthorized) {
        self.mic_btn.enabled = NO;
        [self.mic_btn setTitleColor:[UIColor darkGrayColor] forState:(UIControlStateNormal)];
    }else{
        self.mic_btn.enabled = YES;
        [self.mic_btn setTitleColor:[UIColor whiteColor] forState:(UIControlStateNormal)];
    }
    
    if (video == AVAuthorizationStatusAuthorized && audio == AVAuthorizationStatusAuthorized) {
        self.auth_view.hidden = YES;
        
        self.publisher = [[KSYGPUStreamerKit alloc] initWithDefaultCfg];
        [self.publisher startPreview:self.main_view];
    }else{
        self.auth_view.hidden = NO;
    }
}

-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    
    UIApplication.sharedApplication.idleTimerDisabled = NO;
    [self.publisher.streamerBase stopStream];
}

- (IBAction)switchCamera:(id)sender {
    
    [self.publisher switchCamera];
}

-(IBAction)startPlaying:(UIButton *)sender{
    
    UIApplication.sharedApplication.idleTimerDisabled = YES;
    
    [self.publisher.streamerBase startStream:self.url];
    if (self.publisher.streamerBase.isStreaming) {
        [Toast showWithText:@"已开始直播" inView:self.view];
        sender.hidden = YES;
    }
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return 2;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.row == 0) {
        LiveStreamClearPanelCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"LiveStreamClearPanelCell" forIndexPath:indexPath];
        
        return cell;
    }
    else{
        LiveStreamChatPanelCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"LiveStreamChatPanelCell" forIndexPath:indexPath];
        
//        cell.info_dic = self.dic;

        return cell;
    }
}

-(NSURL *)url{
    
    NSString *ts = [NSString stringWithFormat:@"%.0f",[[NSDate new] timeIntervalSince1970]];
    NSString *nonce = [Utils randomStringId];
    NSString *all_params = [NSString stringWithFormat:@"ts=%@&nonce=%@&user_id=%@",ts,nonce,UserEntity.sharedUser.user_id];
    NSString *token = [Utils encrypt:all_params];
    token = [token stringByReplacingOccurrencesOfString:@"/" withString:@"0_0"];
    
    NSString *app = [Utils randomStringId:2];
    NSString *stream = [Utils randomStringId:2];
    
    NSString *tcUrl = [NSString stringWithFormat:@"%@/%@",self.host,app];
    tcUrl = [tcUrl stringByAppendingFormat:@"?ts=%@&nonce=%@&token=%@/%@",ts,nonce,token,stream];
    
    tcUrl = [NSString stringWithFormat:@"%@/%@/%@",self.host,app,stream];
    
    NSURL *url = [NSURL URLWithString:tcUrl];
    
    return url;
}

- (IBAction)open_camera_auth:(id)sender {
    AVAuthorizationStatus video = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    
    if (video == AVAuthorizationStatusNotDetermined) {
        [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo completionHandler:^(BOOL granted) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self authorize];
            });
        }];
    }
    else if (video == AVAuthorizationStatusRestricted || video == AVAuthorizationStatusDenied) {
        [UIApplication.sharedApplication openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
    }
}

- (IBAction)open_mic_auth:(id)sender {
    AVAuthorizationStatus audio = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio];

    if (audio == AVAuthorizationStatusNotDetermined) {
        [AVCaptureDevice requestAccessForMediaType:AVMediaTypeAudio completionHandler:^(BOOL granted) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self authorize];
            });
        }];
    }
    else if (audio == AVAuthorizationStatusRestricted || audio == AVAuthorizationStatusDenied) {
        [UIApplication.sharedApplication openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
    }
}

- (IBAction)dismissVC:(id)sender {
    [self.publisher.streamerBase stopStream];
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end
