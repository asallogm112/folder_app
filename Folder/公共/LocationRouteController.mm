//
//  LocationRouteController.m
//  Folder
//
//  Created by chen on 2020/6/5.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "LocationRouteController.h"

#import <CoreLocation/CoreLocation.h>
#import <BaiduMapAPI_Map/BMKMapComponent.h>
#import <BaiduMapAPI_Base/BMKBaseComponent.h>
#import <BaiduMapAPI_Search/BMKSearchComponent.h>
#import <BMKLocationKit/BMKLocationManager.h>
#import "Toast.h"

@interface LocationRouteController ()<BMKLocationManagerDelegate,BMKMapViewDelegate,BMKRouteSearchDelegate,CLLocationManagerDelegate>

@property (weak, nonatomic) IBOutlet BMKMapView *map_view;
@property (nonatomic, strong) BMKLocationManager *locationManager;
@property (nonatomic, strong) CLLocationManager *clManager;

@property (nonatomic, strong) BMKPolylineView *polylineView;
@property (nonatomic, strong) BMKUserLocation *userLocation;

@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UILabel *address_label;

@property (weak, nonatomic) IBOutlet UIButton *back_btn;

@end

@implementation LocationRouteController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    //初始化实例
    _locationManager = [[BMKLocationManager alloc] init];
    //设置delegate
    _locationManager.delegate = self;
    //设置返回位置的坐标系类型
    _locationManager.coordinateType = BMKLocationCoordinateTypeBMK09LL;
    //设置距离过滤参数
    _locationManager.distanceFilter = kCLDistanceFilterNone;
    //设置预期精度参数
    _locationManager.desiredAccuracy = kCLLocationAccuracyBest;
    //设置应用位置类型
    _locationManager.activityType = CLActivityTypeAutomotiveNavigation;
    //设置是否自动停止位置更新
    _locationManager.pausesLocationUpdatesAutomatically = NO;
    //设置是否允许后台定位
    //_locationManager.allowsBackgroundLocationUpdates = YES;
    //设置位置获取超时时间
    _locationManager.locationTimeout = 10;
    //设置获取地址信息超时时间
    _locationManager.reGeocodeTimeout = 10;
     
    [_locationManager startUpdatingLocation];
    [_locationManager startUpdatingHeading];
      
    self.map_view.userTrackingMode = BMKUserTrackingModeHeading;
    self.map_view.delegate = self;
    self.map_view.showsUserLocation = YES;
    self.map_view.rotateEnabled = NO;
    self.map_view.zoomLevel = 17;
    
    if (self.latitude && self.longitude) { //目的地pin
        BMKPointAnnotation* annotation = [[BMKPointAnnotation alloc]init];
        annotation.coordinate = CLLocationCoordinate2DMake(self.latitude, self.longitude);
        [self.map_view addAnnotation:annotation];
        
        self.name_label.text = self.name;
        self.address_label.text = self.address;
    }
    [self authorizationStatus];

}
 
-(void)authorizationStatus{
    
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    
    if (status == kCLAuthorizationStatusAuthorizedAlways || status == kCLAuthorizationStatusAuthorizedWhenInUse) {
        
        [self.locationManager startUpdatingLocation];
        [self.locationManager startUpdatingHeading];
        
    }else if (status == kCLAuthorizationStatusNotDetermined){
        
        self.clManager = [[CLLocationManager alloc]init];
        self.clManager.delegate = self;
        [self.clManager requestWhenInUseAuthorization];
        
    }else{
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"提示" message:@"未打开位置权限,请授权" preferredStyle:(UIAlertControllerStyleAlert)];
        [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
            [Toast showWithText:@"未授权定位服务" inView:nil];
            [self popVC:nil];
        }]];
        [alert addAction:[UIAlertAction actionWithTitle:@"去设置" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
        }]];
        [self presentViewController:alert animated:YES completion:nil];
    }
}

-(void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status{
    if (status != kCLAuthorizationStatusNotDetermined) {
        [self authorizationStatus];
    }
}

-(void)locationManagerDidChangeAuthorization:(CLLocationManager *)manager API_AVAILABLE(ios(14.0)){
    if (manager.authorizationStatus != kCLAuthorizationStatusNotDetermined) {
        [self authorizationStatus];
    }
}

- (void)BMKLocationManager:(BMKLocationManager * _Nonnull)manager didUpdateLocation:(BMKLocation * _Nullable)location orError:(NSError * _Nullable)error{
    
    [manager stopUpdatingLocation];
    
    if (_userLocation == nil) {
        _userLocation = [[BMKUserLocation alloc]init];
    }
    
    CLLocation *cl_location = location.location;
    _userLocation.location = cl_location;
    
    [self.map_view updateLocationData:_userLocation];
    [self.map_view setCenterCoordinate:_userLocation.location.coordinate animated:YES];
    
    //路径规划
    BMKRouteSearch *routeSearch = [[BMKRouteSearch alloc]init];
    routeSearch.delegate = self;
    
    BMKWalkingRoutePlanOption *option = [[BMKWalkingRoutePlanOption alloc] init];
    
    BMKPlanNode *start = [[BMKPlanNode alloc]init];
    start.pt = cl_location.coordinate;
    
    BMKPlanNode *end = [[BMKPlanNode alloc]init];
    end.pt = CLLocationCoordinate2DMake(self.latitude, self.longitude);
    
    option.from = start;
    option.to = end;
    
    [routeSearch walkingSearch:option];
}

-(void)BMKLocationManager:(BMKLocationManager *)manager didUpdateHeading:(CLHeading *)heading{
    if (_userLocation == nil) {
        _userLocation = [[BMKUserLocation alloc]init];
    }
    _userLocation.heading = heading;
    [self.map_view updateLocationData:_userLocation];
}

-(void)BMKLocationManager:(BMKLocationManager *)manager didFailWithError:(NSError *)error{
    [manager stopUpdatingLocation];
    [manager stopUpdatingHeading];
}


#pragma mark - BMKMapViewDelegate
- (BMKAnnotationView *)mapView:(BMKMapView *)mapView viewForAnnotation:(id <BMKAnnotation>)annotation{
    
    if ([annotation isKindOfClass:[BMKPointAnnotation class]]){
        
        BMKAnnotationView *annotationView = [mapView dequeueReusableAnnotationViewWithIdentifier:@"BMKAnnotationView"];
        if (annotationView == nil) {
            annotationView = [[BMKAnnotationView alloc]initWithAnnotation:annotation reuseIdentifier:@"BMKAnnotationView"];
            annotationView.image = [UIImage imageNamed:@"location_pin"];
        }
        return annotationView;
    }
    return nil;
}

- (BMKOverlayView *)mapView:(BMKMapView *)mapView viewForOverlay:(id <BMKOverlay>)overlay{
    if ([overlay isKindOfClass:[BMKPolyline class]]){
        
        if (self.polylineView == nil) {
            BMKPolylineView *polylineView = [[BMKPolylineView alloc] initWithPolyline:overlay];
            polylineView.strokeColor = [UIColor redColor];
            polylineView.lineWidth = 3;
            polylineView.lineCapType = kBMKLineCapRound;
            self.polylineView = polylineView;
        }
        return self.polylineView;
    }
    return nil;
}

- (void)onGetWalkingRouteResult:(BMKRouteSearch *)searcher result:(BMKWalkingRouteResult *)result errorCode:(BMKSearchErrorCode)error{
    
    int pointCount = 0;
    BMKWalkingRouteLine *route = result.routes.firstObject;
    for (BMKWalkingStep *step in route.steps) {
        pointCount += step.pointsCount;
    }
    
    BMKMapPoint *points = new BMKMapPoint[pointCount];
    int index = 0;
    for (BMKWalkingStep *step in route.steps) {
        
        for (int i = 0; i < step.pointsCount; i++) {
            points[index].x = step.points[i].x;
            points[index].y = step.points[i].y;
            index ++;
        }
    }

    BMKPolyline *polyline = [BMKPolyline polylineWithPoints:points count:pointCount];
    [self.map_view addOverlay:polyline];
    [self mapViewFitPolyline:polyline];
}

//根据polyline设置地图范围
- (void)mapViewFitPolyline:(BMKPolyline *)polyline {
    
    double leftTop_x, leftTop_y, rightBottom_x, rightBottom_y;
    if (polyline.pointCount < 1) {
        return;
    }
    BMKMapPoint pt = polyline.points[0];
    leftTop_x = pt.x;
    leftTop_y = pt.y;
    
    rightBottom_x = pt.x;
    rightBottom_y = pt.y;
    
    for (int i = 1; i < polyline.pointCount; i++) {
        BMKMapPoint point = polyline.points[i];
        if (point.x < leftTop_x) {
            leftTop_x = point.x;
        }
        if (point.x > rightBottom_x) {
            rightBottom_x = point.x;
        }
        if (point.y < leftTop_y) {
            leftTop_y = point.y;
        }
        if (point.y > rightBottom_y) {
            rightBottom_y = point.y;
        }
    }
    BMKMapRect rect;
    rect.origin = BMKMapPointMake(leftTop_x, leftTop_y);
    rect.size = BMKMapSizeMake(rightBottom_x - leftTop_x, rightBottom_y - leftTop_y);
    
    UIEdgeInsets padding = UIEdgeInsetsMake(40, 40, 40, 40);
    
    [self.map_view setVisibleMapRect:rect edgePadding:padding animated:YES];
}

- (IBAction)locate_to_myself:(id)sender {
    
    [self.map_view setCenterCoordinate:_userLocation.location.coordinate animated:YES];
}

- (IBAction)navigate_route:(id)sender {
}


- (IBAction)popVC:(id)sender {
    [self.clManager stopUpdatingLocation];

    [self.locationManager stopUpdatingHeading];
    [self.locationManager stopUpdatingLocation];
    [self.navigationController popViewControllerAnimated:YES];
}

@end
