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

@property (nonatomic, strong) NSString *moment_id;

//options
@property (nonatomic, strong) NSString *reply_to_cid; //回复 commnet`s id
@property (nonatomic, strong) NSString *reply_to_userid; //回复 who`s uid
@property (nonatomic, strong) NSString *reply_to_nickname; //回复who
@property (nonatomic, strong) NSString *inputted_content; //输入的内容

@property (nonatomic, copy) void (^inputted)(NSString *inputted);
@property (nonatomic, copy) void (^success)(NSDictionary *comment);
 
+(instancetype)show;

@end

NS_ASSUME_NONNULL_END
