//
//  MomentVRCell.m
//  Folder
//
//  Created by chen on 2020/8/24.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "MomentVRCell.h"
#import <SDWebImage.h>
#import <SceneKit/SceneKit.h>
#import "VrSceneController.h"

@interface MomentVRCell ()
{
    SCNView *_scnView;
    SCNNode *_cameraNode;
    SCNSphere *_sphere;
}

@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UILabel *title_label;

@property (weak, nonatomic) IBOutlet UIButton *vr_btn;

@property (weak, nonatomic) IBOutlet UIView *container_view;

@property (weak, nonatomic) IBOutlet UILabel *time_label;

@property(nonatomic, strong) NSDictionary *dic;
@end

@implementation MomentVRCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    [self setup];
}
 
-(void)setup{
    
    SCNView *scnView = [[SCNView alloc]init];
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    
    CGFloat w = width - 71 - 30;
    CGFloat h = w*3/4;
    scnView.frame = CGRectMake(0, 0, w, h);
    scnView.backgroundColor = [UIColor groupTableViewBackgroundColor];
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
    
    self.title_label.text = _dic[@"title"];
    
    NSDictionary *user_dic = _dic[@"shop"];
    
    if (user_dic == nil) {
        user_dic = dic[@"user"];
    }
    NSDictionary *avatar_dic = user_dic[@"avatar_image"];
    
    [self.avatar_btn sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]] forState:(UIControlStateNormal) placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
    
    self.name_label.text = user_dic[@"name"] ? : user_dic[@"nickname"];
    
    //---vr----
    NSDictionary *vr = _dic[@"vr_image"];
    
    NSURL *url = [NSURL URLWithString:vr[@"image_url_large"]];
    
    __weak typeof(self) ws = self;
    [[SDWebImageManager sharedManager] loadImageWithURL:url options:0 progress:nil completed:^(UIImage * _Nullable image, NSData * _Nullable data, NSError * _Nullable error, SDImageCacheType cacheType, BOOL finished, NSURL * _Nullable imageURL) {
        
        if (image) {
            __strong typeof(self) self = ws;
            self->_sphere.firstMaterial.diffuse.contents = image;
        }
    }];
}

- (IBAction)push_vr_vc:(id)sender {
    UIImage *image = _sphere.firstMaterial.diffuse.contents;
    if (image == nil) {
        return;
    }
    VrSceneController *vc = [[VrSceneController alloc]init];
    vc.image = image;
    UINavigationController *navi = (id)self.window.rootViewController;
    
    [navi pushViewController:vc animated:YES];
}
@end
