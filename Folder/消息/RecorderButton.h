//
//  RecorderButton.h
//  Nearby
//
//  Created by chen on 2020/2/23.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
 @protocol ChatRecorderDelegate <NSObject>
 - (void)audioRecorderStartRecording;
 - (void)audioRecorderDidFinishRecording:(NSString *)relative_url duration:(NSUInteger)duration;
 - (void)audioRecorderCancelled;
 @end

@interface RecorderButton : UIButton

@property (nonatomic, strong) NSString *sender_id;
@property (nonatomic,weak) id<ChatRecorderDelegate> delegate;

@end

NS_ASSUME_NONNULL_END
