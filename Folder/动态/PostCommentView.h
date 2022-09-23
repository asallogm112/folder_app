//
//  PostCommentView.h
//  Folder
//
//  Created by chen on 2020/6/1.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PostCommentView : UIView

////required
//@property (nonatomic, strong) NSString *moment_id;
//
////options
//@property (nonatomic, strong) NSString *reply_to_cid; //回复 commnet`s id
//@property (nonatomic, strong) NSString *reply_to_uid; //回复 who`s uid
//@property (nonatomic, strong) NSString *reply_to_nickname; //回复who 用于输入框显示

@property (nonatomic, strong) NSString *inputted_content; //输入的内容
@property (nonatomic, strong) NSString *placeholder;

@property (nonatomic, copy) void (^cancelBlock)(NSString *text);
@property (nonatomic, copy) void (^completionBlock)(NSString *text);

-(void)showAnimated;

+(instancetype)showAnimated;

@end

NS_ASSUME_NONNULL_END
