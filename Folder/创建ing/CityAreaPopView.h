//
//  CityAreaPopView.h
//  Folder
//
//  Created by chen on 2022/4/19.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface CityAreaPopView : UIView

-(void)showAnimated:(void (^)(NSDictionary *info))completion;

@end

NS_ASSUME_NONNULL_END
