//
//  EventForwardBtn.h
//  Folder
//
//  Created by chen on 2022/7/3.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol EventDeliverDelegate <NSObject>

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event;
-(void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event;
-(void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)even;

@end

@interface EventForwardBtn : UIButton

@property (nonatomic, weak) id<EventDeliverDelegate> delegate;
@end

NS_ASSUME_NONNULL_END
