//
//  CommentListView.h
//  Folder
//
//  Created by chen on 2020/5/14.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h> 

NS_ASSUME_NONNULL_BEGIN

@interface CommentListView : UIView
  
@property (weak, nonatomic) IBOutlet UILabel *title_label;

@property (nonatomic, strong) NSString *moment_id;
@property (nonatomic, strong) NSString *publisher_id;

//options
@property (nonatomic, strong) NSString *reply_to_cid;

-(void)showAnimated;

@end

NS_ASSUME_NONNULL_END
