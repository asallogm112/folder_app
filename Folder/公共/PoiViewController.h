//
//  LocationPickController.h
//  Folder
//
//  Created by chen on 2020/4/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <BaiduMapAPI_Search/BMKPoiSearchType.h>

NS_ASSUME_NONNULL_BEGIN

@interface LocationPickController : UIViewController

@property (nonatomic, copy) void(^didSelectPOI)(BMKPoiInfo *poi);

@end

NS_ASSUME_NONNULL_END
