//
//  MomentVRCell.h
//  Folder
//
//  Created by chen on 2020/8/24.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface MomentVRCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIButton *avatar_btn;
@property (weak, nonatomic) IBOutlet UIButton *location_btn;
@property (weak, nonatomic) IBOutlet UIButton *comment_btn;
@property (weak, nonatomic) IBOutlet UIButton *like_btn;
@property (weak, nonatomic) IBOutlet WKWebView *web_view;
@property (weak, nonatomic) IBOutlet UIButton *vr_btn;

-(void)fill_view:(NSDictionary *)model;

@end

NS_ASSUME_NONNULL_END
