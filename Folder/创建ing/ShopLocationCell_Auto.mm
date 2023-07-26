//
//  ShopLocationCell_Auto.m
//  Folder
//
//  Created by chen on 2022/4/18.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "ShopLocationCell_Auto.h"
#import <CoreLocation/CoreLocation.h>
#import <BaiduMapAPI_Map/BMKMapComponent.h>
#import <BMKLocationKit/BMKLocationManager.h>
#import <BaiduMapAPI_Search/BMKGeocodeSearch.h>
#import "CityAreaPopView.h"
#import "LocationPickerController.h"
#import "Toast.h"
#import <BMKLocationKit/BMKLocationAuth.h>

@interface ShopLocationCell_Auto ()<BMKLocationManagerDelegate, CLLocationManagerDelegate,              BMKGeoCodeSearchDelegate,UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UITextField *address_field;
@property (weak, nonatomic) IBOutlet UILabel *pca_label;
@property (weak, nonatomic) IBOutlet UIView *map_view_container;

@property (nonatomic, strong) BMKLocationManager *thirdManager;
@property (nonatomic, strong) CLLocationManager *clManager;

@property (nonatomic, strong) CityAreaPopView *area_pop_view;
@property (nonatomic, strong) BMKUserLocation *userLocation;

@property (nonatomic, strong) BMKMapView *map_view;

@property (weak, nonatomic) IBOutlet UIView *pca_border_view;
@property (weak, nonatomic) IBOutlet UIView *address_border_view;

@end

@implementation ShopLocationCell_Auto

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.area_pop_view = [[UINib nibWithNibName:@"CityAreaPopView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    
    //baidu map
    [BMKMapManager setAgreePrivacy:YES];
    [[BMKLocationAuth sharedInstance] setAgreePrivacy:YES];
    //Sgo8cx2KzMXrMOGVqScXB2WqlWxC8SYc company
    //ynDlE9VXVWdrxlfinffu6eB2dgMce8LY myself
    [[BMKMapManager sharedInstance] start:@"Sgo8cx2KzMXrMOGVqScXB2WqlWxC8SYc" generalDelegate:nil];
    
    BMKMapView *map_view = [[BMKMapView alloc]initWithFrame:self.map_view_container.bounds];
    map_view.userTrackingMode = BMKUserTrackingModeHeading;
    map_view.showsUserLocation = YES;
    map_view.userInteractionEnabled = NO;
    map_view.zoomLevel = 16;
    
    self.map_view = map_view;
    [self.map_view_container addSubview:map_view];
    
    self.pca_border_view.layer.borderColor = [UIColor lightGrayColor].CGColor;
    self.address_border_view.layer.borderColor = [UIColor lightGrayColor].CGColor;
}

-(void)setParams_dic:(NSMutableDictionary *)params_dic{
    _params_dic = params_dic;
    
    if (_params_dic[@"province"] && _params_dic[@"city"]) {
        self.pca_label.text = [NSString stringWithFormat:@"%@ %@ %@",_params_dic[@"province"],_params_dic[@"city"],_params_dic[@"area"]];
    }
    
    self.address_field.text = _params_dic[@"address"];
    
    double latitude = [_params_dic[@"latitude"] doubleValue];
    double longitude = [_params_dic[@"longitude"] doubleValue];

    if (latitude > 0 && longitude > 0) {
        [self.map_view setCenterCoordinate:CLLocationCoordinate2DMake(latitude, longitude)];
    }
}

-(void)textFieldDidEndEditing:(UITextField *)textField{
    
    BMKGeoCodeSearchOption *option = [[BMKGeoCodeSearchOption alloc]init];
    if (textField.text.length == 0) {
        option.address = self.pca_label.text;
    }else{
        option.city = self.pca_label.text;
        option.address = textField.text;
    }
    
    BMKGeoCodeSearch *geoSearch = [[BMKGeoCodeSearch alloc]init];
    
    geoSearch.delegate = self;
    [geoSearch geoCode:option];
    
    [self.params_dic setValue:textField.text forKey:@"address"];
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    
    [textField resignFirstResponder];
    return YES;
}

-(void)authorizationStatus{
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    
    if (status == kCLAuthorizationStatusAuthorizedAlways || status == kCLAuthorizationStatusAuthorizedWhenInUse) {
        
        [self.thirdManager startUpdatingLocation];
        [self.thirdManager startUpdatingHeading];
        
    }else if (status == kCLAuthorizationStatusNotDetermined){
        
        self.clManager = [[CLLocationManager alloc]init];
        self.clManager.delegate = self;
        [self.clManager requestWhenInUseAuthorization];
        
    }else{
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"提示" message:@"未打开位置权限,请授权" preferredStyle:(UIAlertControllerStyleAlert)];
        [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
            [Toast showWithText:@"未授权定位服务" inView:nil];
        }]];
        
        [alert addAction:[UIAlertAction actionWithTitle:@"去设置" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
        }]];
        [UIApplication.sharedApplication.keyWindow.rootViewController presentViewController:alert animated:YES completion:nil];
    }
}

//API_AVAILABLE(ios(4.2, 14.0))
-(void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status {
    if (status != kCLAuthorizationStatusNotDetermined) {
        [self authorizationStatus];
    }
}

-(void)locationManagerDidChangeAuthorization:(CLLocationManager *)manager API_AVAILABLE(ios(14.0)){
    if (manager.authorizationStatus != kCLAuthorizationStatusNotDetermined) {
        [self authorizationStatus];
    }
}

//点击 ->使用当前位置
-(void)BMKLocationManager:(BMKLocationManager *)manager didUpdateLocation:(BMKLocation *)location orError:(NSError *)error{
    [manager stopUpdatingLocation];
    
    if (_userLocation == nil) {
        _userLocation = [[BMKUserLocation alloc]init];
    }
    _userLocation.location = location.location;
    
    [self.map_view updateLocationData:_userLocation];
    [self.map_view setCenterCoordinate:location.location.coordinate];
    
    BMKGeoCodeSearch *geoCoder = [[BMKGeoCodeSearch alloc]init];
    geoCoder.delegate = self;
    BMKReverseGeoCodeSearchOption *option = [[BMKReverseGeoCodeSearchOption alloc]init];
    option.location = location.location.coordinate;
    [geoCoder reverseGeoCode:option];
    
    [self.params_dic setValue:@(location.location.coordinate.latitude) forKey:@"latitude"];
    [self.params_dic setValue:@(location.location.coordinate.longitude) forKey:@"longitude"];
}

-(void)BMKLocationManager:(BMKLocationManager *)manager didUpdateHeading:(CLHeading *)heading{
    //不要stopUpdatingHeading, 因为 heading 实时变化的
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

//根据 ->地址 解析 ->经纬度, 点击使用当前位置
- (void)onGetReverseGeoCodeResult:(BMKGeoCodeSearch *)searcher result:(BMKReverseGeoCodeSearchResult *)result errorCode:(BMKSearchErrorCode)error{
    
    if (error || result == nil) {
        return;
    }
    
    BMKAddressComponent *info = result.addressDetail;
    
    self.pca_label.text = [NSString stringWithFormat:@"%@ %@ %@",info.province, info.city, info.district];
    self.address_field.text = [NSString stringWithFormat:@"%@ %@",info.streetName, info.streetNumber];
    
    [self.params_dic setValue:info.province forKey:@"province"];
    [self.params_dic setValue:info.city forKey:@"city"];
    [self.params_dic setValue:info.district forKey:@"area"];
    
    [self.params_dic setValue:self.address_field.text forKey:@"address"];
}

//用户输入地址 结束
- (void)onGetGeoCodeResult:(BMKGeoCodeSearch *)searcher result:(BMKGeoCodeSearchResult *)result errorCode:(BMKSearchErrorCode)error{
    
    if (error || result == nil) {
        return;
    }
    [self.map_view setCenterCoordinate:result.location];
    [self.params_dic setValue:@(result.location.latitude) forKey:@"latitude"];
    [self.params_dic setValue:@(result.location.longitude) forKey:@"longitude"];
}

-(BMKLocationManager *)thirdManager{
    if (_thirdManager == nil) {
        
        _thirdManager = [[BMKLocationManager alloc] init];
        _thirdManager.delegate = self;
        _thirdManager.coordinateType = BMKLocationCoordinateTypeBMK09LL;
        _thirdManager.distanceFilter = kCLDistanceFilterNone;
        _thirdManager.desiredAccuracy = kCLLocationAccuracyBest;
        _thirdManager.activityType = CLActivityTypeAutomotiveNavigation;
        _thirdManager.pausesLocationUpdatesAutomatically = NO;
        _thirdManager.locationTimeout = 10;
        _thirdManager.reGeocodeTimeout = 10;
        
        [_thirdManager startUpdatingLocation];
        [_thirdManager startUpdatingHeading];
    }
    return _thirdManager;
}

- (IBAction)pick_location:(id)sender {
    
    UINavigationController *navi = (id)UIApplication.sharedApplication.keyWindow.rootViewController;
    
    LocationPickerController *vc = [[LocationPickerController alloc]init];
    
    vc.latitude = [self.params_dic[@"latitude"] doubleValue];
    vc.longitude = [self.params_dic[@"longitude"] doubleValue];

    vc.completion = ^(BMKPoiInfo * _Nonnull poi) {
        
        [self.params_dic setValue:poi.area forKey:@"area"];
        [self.params_dic setValue:poi.name forKey:@"address"];
        [self.params_dic setValue:@(poi.pt.latitude) forKey:@"latitude"];
        [self.params_dic setValue:@(poi.pt.longitude) forKey:@"longitude"];
        [self setParams_dic:self.params_dic];
    };
    [navi pushViewController:vc animated:YES];
}

- (IBAction)select_city:(id)sender {
    [self endEditing:YES];
    [self.superview endEditing:YES];
    
    [self.area_pop_view showAnimated:^(NSDictionary * _Nonnull info) {
        
        self.pca_label.text = [NSString stringWithFormat:@"%@ %@ %@",info[@"province"],info[@"city"],info[@"area"]];
        
        [self textFieldDidEndEditing:self.address_field];
        
        [self.params_dic setValue:info[@"province"] forKey:@"province"];
        [self.params_dic setValue:info[@"city"] forKey:@"city"];
        [self.params_dic setValue:info[@"area"] forKey:@"area"];
    }];
}

- (IBAction)locate_myself:(id)sender {
    [self.superview endEditing:YES];
    [self authorizationStatus];
}

-(void)willMoveToSuperview:(UIView *)newSuperview{
    
    if (newSuperview == nil) {
        [self.map_view viewWillDisappear];
    }else{
        [self.map_view viewWillAppear];
    }
}
@end
