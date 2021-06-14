//
//  ChatMenuPanel.h
//  Folder
//
//  Created by chen on 2020/6/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ChatMenuPanel : UIView

@property (nonatomic, weak) id<UICollectionViewDelegate> delegate;

+(instancetype)new NS_UNAVAILABLE;
-(instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
