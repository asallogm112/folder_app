//
//  LocationRouteController.h
//  Folder
//
//  Created by chen on 2020/6/5.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface LocationRouteController : UIViewController

@property (nonatomic, assign) double latitude;
@property (nonatomic, assign) double longitude;

@property (nonatomic, strong) NSString *name;
@property (nonatomic, strong) NSString *address;

@end

NS_ASSUME_NONNULL_END
