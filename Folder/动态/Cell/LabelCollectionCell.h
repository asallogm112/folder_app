//
//  LabelCollectionCell.h
//  Folder
//
//  Created by chen on 2020/5/9.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface LabelCollectionCell : UICollectionViewCell

@property (weak, nonatomic) IBOutlet UILabel *text_label;
@property (weak, nonatomic) IBOutlet UIView *bg_view;

@end

NS_ASSUME_NONNULL_END
