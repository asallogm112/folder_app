//
//  UploadingProgressView.h
//  Folder
//
//  Created by chen on 2022/7/2.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UploadingProgressView : UIView

-(void)showWithSnapView:(UIView *)view fromRect:(CGRect)frame;
-(void)update_progress:(float)progress;

@end

NS_ASSUME_NONNULL_END
