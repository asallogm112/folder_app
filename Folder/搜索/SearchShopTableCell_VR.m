//
//  SearchShopTableCell_VR.m
//  Folder
//
//  Created by chen on 2022/7/8.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "SearchShopTableCell_VR.h"
#import "SceneKit/SceneKit.h"
#import "SDWebImage.h"
#import "LocationRouteController.h"
#import "VrSceneController.h"


@interface SearchShopTableCell_VR ()
{
    SCNView *_scnView;
    SCNNode *_cameraNode;
    SCNSphere *_sphere;
}

@property (weak, nonatomic) IBOutlet UIButton *avatar_image;
@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UIView *container_view;
@property (weak, nonatomic) IBOutlet UILabel *address_label;

@property (nonatomic, strong) NSDictionary *dic;
@end

@implementation SearchShopTableCell_VR

- (void)awakeFromNib {
    [super awakeFromNib];
    
    [self setup];
}

-(void)setup{
    
    SCNView *scnView = [[SCNView alloc]init];
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    
    CGFloat w = width - 90;
    CGFloat h = w*4/5;
    scnView.frame = CGRectMake(0, 0, w, h);
    [self.container_view insertSubview:scnView atIndex:0];
    
    scnView.scene = [SCNScene scene];
    
    SCNCamera *camera = [SCNCamera camera];
    camera.fieldOfView = 100;
    camera.automaticallyAdjustsZRange = YES;
    
    SCNNode *cameraNode = [SCNNode node];
    cameraNode.position = SCNVector3Zero;
    cameraNode.camera = camera;
    
    SCNSphere *sphere = [SCNSphere sphereWithRadius:20];
    sphere.segmentCount = 50;
    sphere.firstMaterial.cullMode = SCNCullModeFront;
    _sphere = sphere;

    SCNNode *vrNode = [SCNNode node];
    vrNode.position = SCNVector3Zero;
    vrNode.geometry = sphere;
    
    [scnView.scene.rootNode addChildNode:cameraNode];
    [scnView.scene.rootNode addChildNode:vrNode];
    
    _scnView = scnView;
    _cameraNode = cameraNode;
    
    SCNAction *rotate = [SCNAction rotateByAngle:2*M_PI aroundAxis:SCNVector3Make(0, 1, 0) duration:40];
    [cameraNode runAction:[SCNAction repeatActionForever:rotate]];
}

-(void)fill_view:(NSDictionary *)dic{
    
    _dic = dic;
    
    NSDictionary *avatar_dic = dic[@"avatar_image"];
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]] forState:(UIControlStateNormal)];
    
    self.name_label.text = dic[@"name"];
    
    self.address_label.text = [NSString stringWithFormat:@"%@ %@ %@",dic[@"city"],dic[@"area"],dic[@"address"]];
    
    //---vr----
    NSArray *vr_image_list = dic[@"vr_image_list"];
    
    NSDictionary *vr;
    
    if (vr_image_list.count > 0) {
        vr = vr_image_list.firstObject;
    }else{
        NSArray *banner_list = dic[@"banner_list"];
        
        if (banner_list.count == 0) {
            return;
        }
        vr = vr_image_list.firstObject;
    }
    
    NSURL *url = [NSURL URLWithString:vr[@"image_url_large"]];
    
    __weak typeof(self) ws = self;
    [[SDWebImageManager sharedManager] loadImageWithURL:url options:0 progress:nil completed:^(UIImage * _Nullable image, NSData * _Nullable data, NSError * _Nullable error, SDImageCacheType cacheType, BOOL finished, NSURL * _Nullable imageURL) {
        
        if (image) {
            __strong typeof(self) self = ws;
            self->_sphere.firstMaterial.diffuse.contents = image;
        }
    }];
}

- (IBAction)map_navigate_route:(id)sender {
    
    LocationRouteController *vc = [[LocationRouteController alloc]init];
    
    vc.latitude = [_dic[@"latitude"] doubleValue];
    vc.longitude = [_dic[@"longitude"] doubleValue];
    vc.name = _dic[@"name"];
    vc.address = _dic[@"address"];
    
    UINavigationController *root = (id)UIApplication.sharedApplication.keyWindow.rootViewController;
    
    [root pushViewController:vc animated:YES];
}

- (IBAction)push_vr_vc:(id)sender {
    UIImage *vr_image = _sphere.firstMaterial.diffuse.contents;

    if (vr_image) {
        VrSceneController *vc = [[VrSceneController alloc]init];
        vc.image = vr_image;
        UINavigationController *navi = (id)self.window.rootViewController;
        
        [navi pushViewController:vc animated:YES];
    }
}

-(void)dealloc{
    NSArray *vr_image_list = _dic[@"vr_image_list"];
    
    NSDictionary *vr;
    
    if (vr_image_list.count > 0) {
        vr = vr_image_list.firstObject;
    }else{
        return;
    }
    //减少内存 (VR 图片比较大)
    [[[SDWebImageManager sharedManager] imageCache] removeImageForKey:vr[@"image_url_large"] cacheType:(SDImageCacheTypeMemory) completion:nil];
}
@end
