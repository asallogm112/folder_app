//
//  CategoryGoodsCell.h
//  Folder
//
//  Created by chen on 2021/1/18.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface CategoryGoodsCell : UICollectionViewCell

@property (weak, nonatomic) IBOutlet UIButton *check_btn;

-(void)fill_view:(NSDictionary *)model;

@end

NS_ASSUME_NONNULL_END
