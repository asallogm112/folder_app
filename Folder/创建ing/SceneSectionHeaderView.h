//
//  SceneSectionHeaderView.h
//  Folder
//
//  Created by chen on 2022/4/22.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface SceneSectionHeaderView : UICollectionReusableView

@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UILabel *required_label;

@end

NS_ASSUME_NONNULL_END
