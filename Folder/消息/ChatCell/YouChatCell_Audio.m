//
//  YouChatCell_Audio.m
//  NettyTest
//
//  Created by chen on 2020/1/6.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "YouChatCell_Audio.h"
#import "AudioTool.h"
#import "DBTool.h"
#import "Utils.h"
#import <AVKit/AVKit.h>
#import "UserEntity.h"
#import <UIImageView+WebCache.h>

@interface YouChatCell_Audio()

@property (weak, nonatomic) IBOutlet UILabel *durationLabel;
@property (weak, nonatomic) IBOutlet UIImageView *animateImage;
@property (nonatomic, assign) BOOL isPlaying;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *widthConstraint;
@property (weak, nonatomic) IBOutlet UIView *redDotView;

@property(weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (nonatomic, strong) NSURL *absolute_url;
@property (nonatomic, strong) ChatMsgPacket *msgPacket; //播放语音, 隐藏红点

@end

@implementation YouChatCell_Audio

-(void)awakeFromNib{
    [super awakeFromNib];
     
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(playerDidPlayToEndTime) name:AVPlayerItemDidPlayToEndTimeNotification object:nil];
}

- (IBAction)playAudio:(id)sender {
    
    if (self.msgPacket.msg_status != MsgStatus_Read) { //更新红点 ->·
        ReceiptPacket *msg = [ReceiptPacket new];
        msg.msg_status = MsgStatus_Read;
        msg.msg_id = self.msgPacket.msg_id;
        [DBTool updateMsgStatus:msg];
        self.msgPacket.msg_status = MsgStatus_Read; //更新本地cell显示
    }
    
    self.redDotView.hidden = YES;
     
    if (![self.absolute_url.absoluteString isEqualToString: AudioTool.instance.currentUrl.absoluteString]) {
        AudioTool.instance.currentUrl = self.absolute_url;
        self.isPlaying = NO;
    }
    
    if (self.isPlaying) {
        AudioTool.instance.currentUrl = nil;
    }else{
        [self.animateImage startAnimating];
        [[AudioTool instance].player play];
    }
    self.isPlaying = !self.isPlaying;
}

-(void)fill_view:(ChatMsgPacket *)msg{
    
    self.msgPacket = msg; 
    
    self.durationLabel.text=[NSString stringWithFormat:@"%zd''",msg.duration];
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    
    CGFloat min = 74 ;
    width = width - 12 - 44 - 12 - min - 60;
    
    double ratio = (msg.duration / 30.0); //30 秒
    ratio = MIN(ratio, 1);
    width = ratio * width ;
    self.widthConstraint.constant = width + min;
     
    if (msg.msg_status == MsgStatus_Read) {
        self.redDotView.hidden = YES;
    }else{
        self.redDotView.hidden = NO;
    }
    
    //设置头像
    NSString *avatar_url;
    if ([msg.sender_id isEqualToString:UserEntity.sharedUser.user_id]) { //myself
        avatar_url = msg.receiver_avatar;
    }else{
        avatar_url = msg.sender_avatar;
    }
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_url] placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
    
    //设置 音频=>播放绝对路径 -> URL
    if (msg.audio_local_url) { // 自己发送的 , 本地有缓存
        NSString *relative_url = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
        relative_url = [relative_url stringByAppendingPathComponent:[Utils md5:UserEntity.sharedUser.user_id]];
        relative_url = [relative_url stringByAppendingPathComponent:msg.audio_local_url];
        self.absolute_url = [NSURL fileURLWithPath:relative_url];
    }else{ //别发送过来的 , 从网络url播放
        self.absolute_url = [NSURL URLWithString:msg.audio_url];
    }
    
    //如果 AudioTool currentUrl == self.absolute_url 显示播放动画
    if ([self.absolute_url.absoluteString isEqualToString: AudioTool.instance.currentUrl.absoluteString]) {
        self.isPlaying = YES;
        [self.animateImage startAnimating];
    }else{
        self.isPlaying = NO;
        if (_animateImage.animationImages && _animateImage.isAnimating) { //不能用self.
            [_animateImage stopAnimating];
        }
    }
}
   
-(void)playerDidPlayToEndTime{
    self.isPlaying = NO;
    if (_animateImage.animationImages && _animateImage.isAnimating) {
        [_animateImage stopAnimating];
        _animateImage.animationImages = nil;
    }
}

-(UIImageView *)animateImage{
    if (_animateImage.animationImages == nil) {
        NSMutableArray *images=[NSMutableArray new];
        for (int i=1 ; i<4 ;i++) {
            UIImage *img = [UIImage imageNamed:[NSString stringWithFormat:@"receiver_voice_playing_0%d",i]];
            [images addObject:img];
        }
        _animateImage.animationImages=images;
        _animateImage.animationDuration=1;
    }
    return _animateImage;
}

@end
