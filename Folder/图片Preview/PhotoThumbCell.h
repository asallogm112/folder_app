//
//  PhotoSelectionCell.h
//  Nearby
//
//  Created by chen on 2020/3/9.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h> 
#import "AssetAlbumModel.h"


NS_ASSUME_NONNULL_BEGIN

@interface PhotoThumbCell : UICollectionViewCell

@property (nonatomic, assign) BOOL enableSelect; //== 9 是否可以选择
@property (weak, nonatomic) IBOutlet UIButton *check_btn;

-(void)fill_view:(AssetPhotoModel *)asset_model;
@end

NS_ASSUME_NONNULL_END
