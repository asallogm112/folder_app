//
//  AlertActionSheet.h
//  Folder
//
//  Created by chen on 2020/6/15.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
 
typedef void(^NoParamsBlock)(void);

@interface AlertActionSheet : UIView

+(instancetype)show;

-(void)addAction:(NSString *)title handler:(NoParamsBlock)handler;

@end

NS_ASSUME_NONNULL_END
