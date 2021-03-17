//
//  PoiViewController.h
//  Folder
//
//  Created by chen on 2020/4/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

#import <BaiduMapAPI_Map/BMKMapComponent.h>
#import <BaiduMapAPI_Base/BMKBaseComponent.h>
#import <BaiduMapAPI_Search/BMKSearchComponent.h>

NS_ASSUME_NONNULL_BEGIN

@class AMapPOI;

@interface PoiViewController : UIViewController

@property (nonatomic, copy) void(^didSelectPOI)(BMKPoiInfo *poi);

@end

NS_ASSUME_NONNULL_END
