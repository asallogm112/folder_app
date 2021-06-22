//
//  AlbumListView.h
//  Nearby
//
//  Created by chen on 2020/3/11.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class AssetAlbumModel;

@interface AlbumListView : UIView

@property (nonatomic,copy) void(^albumDidSelect)(AssetAlbumModel *album_model);

@property (nonatomic, strong) NSArray *dataSource;
@property (nonatomic, assign) BOOL isShowing;
 
-(void)showAnimated;
-(void)hideAnimated;

@end

NS_ASSUME_NONNULL_END
