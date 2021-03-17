//
//  LocationController.m
//  Folder
//
//  Created by chen on 2020/6/5.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "LocationController.h"
#import <CoreLocation/CoreLocation.h>
#import <BaiduMapAPI_Map/BMKMapComponent.h>

#import <BaiduMapAPI_Base/BMKBaseComponent.h>
#import <BaiduMapAPI_Search/BMKSearchComponent.h>

@interface LocationController ()<CLLocationManagerDelegate,BMKMapViewDelegate,BMKRouteSearchDelegate>

@property (weak, nonatomic) IBOutlet BMKMapView *map_view;
@property (nonatomic, strong) CLLocationManager *locationManager;

@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UILabel *address_label;

@property (nonatomic, assign) BOOL locate_by_user;
@property (nonatomic, strong) BMKUserLocation *user_location;

@property (nonatomic, strong) BMKPolylineView *polylineView;

@property (weak, nonatomic) IBOutlet UIButton *back_btn;
@property (nonatomic, strong) BMKPointAnnotation *my_pin_annotation;

@end

@implementation LocationController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.back_btn.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.70];
    
    _locationManager = [[CLLocationManager alloc]init];
    _locationManager.delegate = self;
    _locationManager.distanceFilter = 50;
    _locationManager.desiredAccuracy = kCLLocationAccuracyBest;
      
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
        [self.locationManager requestWhenInUseAuthorization];
    }else{
        UIAlertController *alert=[UIAlertController alertControllerWithTitle:@"提示" message:@"未打开相册权限,请授权" preferredStyle:(UIAlertControllerStyleAlert)];
        [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
            [self popVC:nil];
        }]];
        [alert addAction:[UIAlertAction actionWithTitle:@"去设置" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
        }]];
        [self presentViewController:alert animated:YES completion:nil];
    }
}


-(void)locationManager:(CLLocationManager *)manager didUpdateHeading:(CLHeading *)newHeading{
    
    if (self.user_location == nil) {
        self.user_location = [[BMKUserLocation alloc]init];
    }
    self.user_location.heading = newHeading;
    [self.map_view updateLocationData:self.user_location];
    
    BMKRouteSearch *routeSearch = [[BMKRouteSearch alloc]init];
    routeSearch.delegate = self;
    
    BMKWalkingRoutePlanOption *option = [[BMKWalkingRoutePlanOption alloc] init];
    
    BMKPlanNode *start = [[BMKPlanNode alloc]init];
    start.pt = self.user_location.location.coordinate;
    
    BMKPlanNode *end = [[BMKPlanNode alloc]init];
    end.pt = CLLocationCoordinate2DMake(self.latitude, self.longitude);
    
    option.from = start;
    option.to = end;
    
    [routeSearch walkingSearch:option];
}

-(void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray<CLLocation *> *)locations{

    [manager stopUpdatingLocation];

    CLLocation *location = locations.firstObject;
     
    self.user_location.location = location;
    
    if (self.locate_by_user) {
        [self.map_view setCenterCoordinate:location.coordinate animated:YES];
    }else{
        [self.map_view updateLocationData:self.user_location];
    }
     
    [self.map_view removeAnnotation:self.my_pin_annotation];
    //我的位置pin
    self.my_pin_annotation = [[BMKPointAnnotation alloc]init];
    self.my_pin_annotation.coordinate = self.user_location.location.coordinate;
    [self.map_view addAnnotation:self.my_pin_annotation];
    
    [self.map_view setCenterCoordinate:self.user_location.location.coordinate animated:YES];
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
    
    UIEdgeInsets padding = UIEdgeInsetsMake(30, 30, 30, 30);
    [self.map_view fitVisibleMapRect:rect edgePadding:padding withAnimated:YES];
}

- (IBAction)locate_to_myself:(id)sender {
    
    self.locate_by_user = YES;
    [self authorizationStatus];
}
 
- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
@end
