//
//  DetailImageCell.h
//  Folder
//
//  Created by chen on 2020/4/24.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AssetAlbumModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface DetailImageCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIImageView *image_view;

-(void)fill_view:(AssetPhotoModel *)dic;
-(void)fill_web:(NSDictionary *)dic;

@end

NS_ASSUME_NONNULL_END
