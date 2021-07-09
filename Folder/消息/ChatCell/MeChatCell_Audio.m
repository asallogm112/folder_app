//
//  MeChatCell_Audio.m
//  NettyTest
//
//  Created by chen on 2020/1/6.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "MeChatCell_Audio.h"
#import "AudioTool.h"
#import "Utils.h"
#import <AVKit/AVKit.h>
#import "UserEntity.h"

@interface MeChatCell_Audio()
 
@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *indicator;
@property (nonatomic, assign) BOOL isPlaying;
@property (nonatomic, strong) NSURL *absolute_url;

@property (weak, nonatomic) IBOutlet UILabel *durationLabel;
@property (weak, nonatomic) IBOutlet UILabel *msg_status_label;

@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet UIImageView *animateImage; //语音playing动画 image
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *widthConstraint;

@end

@implementation MeChatCell_Audio
 
-(void)awakeFromNib{
    [super awakeFromNib];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(playerDidPlayToEndTime) name:AVPlayerItemDidPlayToEndTimeNotification object:nil];
}

- (IBAction)playAudio:(id)sender {
       
    if (![self.absolute_url.absoluteString isEqualToString:AudioTool.instance.currentUrl.absoluteString]) {
        AudioTool.instance.currentUrl = self.absolute_url;
        self.isPlaying = NO; //此时为NO ,执行播放 逻辑
    }
    
    if (self.isPlaying) { //正在播放, 再点击 ->暂停播放
        AudioTool.instance.currentUrl = nil;
    }else{
        [self.animateImage startAnimating];
        [[AudioTool instance].player play];
    }
    self.isPlaying = !self.isPlaying;
}

-(void)fill_view:(ChatMsgPacket *)msg{
      
    self.durationLabel.text=[NSString stringWithFormat:@"%zd''",msg.duration];
    
    self.failedBtn.hidden = YES;
    self.indicator.hidden = YES;
    [self.indicator stopAnimating];
    
    //update msg_status_label
    if (msg.msg_status == MsgStatus_Sending) {
        self.indicator.hidden = NO;
        [self.indicator startAnimating];
        self.msg_status_label.hidden = YES;
    }
    else if (msg.msg_status == MsgStatus_Failed) {
        self.failedBtn.hidden = NO;
        self.msg_status_label.hidden = YES;
    }
    else if (msg.msg_status == MsgStatus_Sent){
        self.msg_status_label.hidden = NO;
        self.msg_status_label.text = @"已发送";
        self.msg_status_label.textColor = [UIColor orangeColor];
    }
    else if (msg.msg_status == MsgStatus_Received){
        self.msg_status_label.hidden = NO;
        self.msg_status_label.text = @"已送达";
        self.msg_status_label.textColor = [UIColor systemGreenColor];
    }
    else if (msg.msg_status == MsgStatus_Read){
        self.msg_status_label.hidden = NO;
        self.msg_status_label.text = @"已读";
        self.msg_status_label.textColor = [UIColor grayColor];
    }
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    
    CGFloat min = 74 ;
    width = width - 12 - 44 - 12 - min - 60;
    
    double ratio = (msg.duration / 30.0);
    ratio = MIN(ratio, 1);
    width = ratio * width;
    self.widthConstraint.constant = width + min;
    
    //设置头像
    NSString *avatar_url;
    if ([msg.sender_id isEqualToString:UserEntity.sharedUser.user_id]) { //myself
        avatar_url = msg.sender_avatar;
    }else{
        avatar_url = msg.receiver_avatar;
    }
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_url] placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
    
    //设置 音频=>播放绝对路径 -> URL
    if (msg.audio_local_url) {
        NSString *relative_url = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
        relative_url = [relative_url stringByAppendingPathComponent:[Utils md5:UserEntity.sharedUser.user_id]];
        relative_url = [relative_url stringByAppendingPathComponent:msg.audio_local_url];
        self.absolute_url = [NSURL fileURLWithPath:relative_url];
    }else{
        self.absolute_url = [NSURL URLWithString:[NSString stringWithFormat:@"https://folder-app.oss-cn-shanghai.aliyuncs.com/%@",msg.audio_url]];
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
    }
}

-(UIImageView *)animateImage{
    if (_animateImage.animationImages == nil) {
        NSMutableArray *images = [NSMutableArray new];
        for (int i = 1 ; i < 4 ;i++) {
            UIImage *img = [UIImage imageNamed:[NSString stringWithFormat:@"sender_voice_playing_0%d",i]];
            [images addObject:img];
        }
        _animateImage.animationImages = images;
        _animateImage.animationDuration = 1;
    }
    return _animateImage;
}

@end
