//
//  Toast.h
//  Nearby
//
//  Created by chen on 2020/3/18.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>


@interface Toast : UIView
  
+(instancetype)showInView:(UIView *)superView; 
+(instancetype)showWithText:(NSString *)text inView:(UIView *)superView;
 
+ (instancetype)new  NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

@end

