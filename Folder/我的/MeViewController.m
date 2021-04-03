//
//  MeViewController.m
//  Nearby
//
//  Created by chen on 2020/3/16.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "MeViewController.h"
#import "WebViewCache.h"
#import <WebKit/WebKit.h>

@interface MeViewController ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>
   

@end

@implementation MeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
     
    
//    NSString *vr = @"https://realsee.com/lianjia/vdrj5DR6qdXDq8Oe/kRmPjrQJyQoAIAIMhATnO6DHDJ9xnKB7/?isnewimsdk=100"; //gallery
    
//    vr = @"https://vr.realsee.cn/vr/K8xbMyPd8b73A62d/k8GnqRzSOhBx9rYyEyy2saF4yAlZfbLV/"; //door
//    vr = @"http://192.168.1.100:5500/tour.html";
//    vr = @"http://127.0.0.1:5500/tour.html";
     
//    [self.web_view loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:vr]]];
     
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return 0;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    return nil;
}

@end
