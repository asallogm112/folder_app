//
//  VrSceneController.m
//  Folder
//
//  Created by chen on 2022/7/8.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "VrSceneController.h"
#import "SceneKit/SceneKit.h"
#import "SceneKit/SceneKit.h"
#import "SpriteKit/SpriteKit.h"
#import "AVKit/AVKit.h"

@interface VrSceneController ()<UIScrollViewDelegate>
{
    CGPoint _prevPoint;
    SCNNode *_scnCamera;
    
    BOOL _shouldReturn;
    SKCameraNode *_skCamera; //weak ref
}
@end

@implementation VrSceneController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self setup_nodes];
    [self setup_scrollView];
}

- (void)setup_nodes{
    
    SCNView *sceneView = [[SCNView alloc]init];
    sceneView.frame = UIScreen.mainScreen.bounds;
    [self.view insertSubview:sceneView atIndex:0];
    
    sceneView.scene = [SCNScene scene];
    
    //camera
    SCNCamera *camera = [SCNCamera camera];
    camera.fieldOfView = 100;
    camera.automaticallyAdjustsZRange = YES;
    
    SCNNode *cameraNode = [SCNNode node];
    cameraNode.camera = camera;
    [sceneView.scene.rootNode addChildNode:cameraNode];
    _scnCamera = cameraNode;

    //image
    SCNSphere *sphere = [SCNSphere sphereWithRadius:60];
    sphere.segmentCount = 60;
    sphere.firstMaterial.cullMode = SCNCullModeFront;
    sphere.firstMaterial.doubleSided = NO;
    
    SCNNode *mediaNode = [SCNNode node];
    mediaNode.geometry = sphere;
    [sceneView.scene.rootNode addChildNode:mediaNode];
    
    if (self.player)
    {
        sphere.firstMaterial.diffuse.contents = [self get_video_scene];
        mediaNode.eulerAngles = SCNVector3Make(M_PI, 0, 0);
    }
    else if (self.image)
    {
        sphere.firstMaterial.diffuse.contents = self.image;
    }
}

-(SKScene *)get_video_scene{
    
    NSString *path = [NSBundle.mainBundle pathForResource:@"vr.mp4" ofType:nil];
    _player = [AVPlayer playerWithURL:[NSURL fileURLWithPath:path]];

    SKVideoNode *videoNode = [[SKVideoNode alloc]initWithAVPlayer:_player];
    [videoNode play];
    [_player play];

    CGSize screen = UIScreen.mainScreen.bounds.size;
    CGFloat scale = UIScreen.mainScreen.scale;
    CGSize size = CGSizeMake(screen.width * scale, screen.height * scale);
    size = CGSizeMake(1080*2, 1920*2);
    
    SKScene *sk_scene = [SKScene sceneWithSize:size];
    videoNode.size = sk_scene.size;
    [sk_scene addChild:videoNode];
    
    sk_scene.scaleMode = SKSceneScaleModeAspectFit;
    
    SKCameraNode *camera = [[SKCameraNode alloc]init];
    sk_scene.camera = camera;
    _skCamera = camera;
    
    return sk_scene;
}

-(void)setup_scrollView{
    
    UIScrollView *scrollView = [[UIScrollView alloc]initWithFrame:UIScreen.mainScreen.bounds];
    
    scrollView.showsVerticalScrollIndicator = NO;
    scrollView.showsHorizontalScrollIndicator = NO;
    CGSize size = UIScreen.mainScreen.bounds.size;
    scrollView.contentSize = CGSizeMake(size.width * 15, size.height * 5);
    scrollView.delegate = self;
    scrollView.scrollsToTop = NO;
    
    [self.view insertSubview:scrollView atIndex:1];
    scrollView.contentOffset = CGPointMake(size.width/2, size.height/2);
}

-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    
    _shouldReturn = YES;
    CGSize size = scrollView.contentSize;
    scrollView.contentOffset = CGPointMake(size.width/2, size.height/2);
    _prevPoint = scrollView.contentOffset;
    _shouldReturn = NO;
}

-(void)scrollViewDidScroll:(UIScrollView *)scrollView{
    
    if (_shouldReturn) {
        return;
    }
    CGPoint cur = scrollView.contentOffset;
    
    CGFloat deltaX = _prevPoint.x - cur.x;
    
    CGFloat deltaY = _prevPoint.y - cur.y;
    
    SCNVector3 vector = _scnCamera.eulerAngles;
    
    CGFloat ny = vector.y + (deltaX / 375) * M_PI_4; //pitch
    
    CGFloat nx = vector.x + (deltaY / 800) * M_PI_4; //yaw
    
    if (nx > M_PI_4 *3/4) { //最顶部
        nx = M_PI_4 *3/4;
    }
    
    if (nx < -M_PI_4) { //最底部
        nx = -M_PI_4;
    }
    
    _scnCamera.eulerAngles = SCNVector3Make(nx, ny, 0);
    _prevPoint = scrollView.contentOffset;
}

-(void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate{
    
    if (!decelerate) {
        _shouldReturn = YES;
        CGSize size = scrollView.contentSize;
        scrollView.contentOffset = CGPointMake(size.width/2, size.height/2);
        _shouldReturn = NO;
    }
}

-(void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView{

    _shouldReturn = YES;
    CGSize size = scrollView.contentSize;
    scrollView.contentOffset = CGPointMake(size.width/2, size.height/2);
    _shouldReturn = NO;
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}
@end
