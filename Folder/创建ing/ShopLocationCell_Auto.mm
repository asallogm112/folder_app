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
#import "LocationPickController.h"
#import "Toast.h"

@interface ShopLocationCell_Auto ()<BMKLocationManagerDelegate, CLLocationManagerDelegate,              BMKGeoCodeSearchDelegate,UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UITextField *address_field;
@property (weak, nonatomic) IBOutlet UILabel *pca_label;
@property (weak, nonatomic) IBOutlet BMKMapView *map_view;

@property (nonatomic, strong) BMKLocationManager *thirdManager;
@property (nonatomic, strong) CLLocationManager *clManager;
@property (nonatomic, strong) CityAreaPopView *area_pop_view;
@property (nonatomic, strong) BMKUserLocation *userLocation;

@property (weak, nonatomic) IBOutlet UIView *border_view;
@property (weak, nonatomic) IBOutlet UIView *border_view2;

@end

@implementation ShopLocationCell_Auto

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.area_pop_view = [[UINib nibWithNibName:@"CityAreaPopView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    self.map_view.userTrackingMode = BMKUserTrackingModeHeading;
    self.map_view.showsUserLocation = YES;
    self.map_view.userInteractionEnabled = NO;
    self.map_view.zoomLevel = 19;
    
    self.border_view.layer.borderColor = [UIColor lightGrayColor].CGColor;
    self.border_view2.layer.borderColor = [UIColor lightGrayColor].CGColor;
}

-(void)setParams_dic:(NSMutableDictionary *)dic{
    _params_dic = dic;
    
    self.pca_label.text = [NSString stringWithFormat:@"%@ %@ %@",dic[@"province"],dic[@"city"],dic[@"area"]];
    self.address_field.text = dic[@"address"];
    
    double latitude = [dic[@"latitude"] doubleValue];
    double longitude = [dic[@"longitude"] doubleValue];

    if (latitude > 0 && longitude > 0) {
        [self.map_view setCenterCoordinate:CLLocationCoordinate2DMake(latitude, longitude)];
    }
}

- (IBAction)locate_myself:(id)sender {
    
    [self authorizationStatus];
}

- (IBAction)select_city:(id)sender {
    [self endEditing:YES];
    
    [self.area_pop_view showAnimated:^(NSDictionary * _Nonnull info) {
        
        self.pca_label.text = [NSString stringWithFormat:@"%@ %@ %@",info[@"province"],info[@"city"],info[@"area"]];
        [self textFieldDidEndEditing:self.address_field];
        
        [self.params_dic setValue:info[@"province"] forKey:@"province"];
        [self.params_dic setValue:info[@"city"] forKey:@"city"];
        [self.params_dic setValue:info[@"area"] forKey:@"area"];
    }];
}

-(void)textFieldDidEndEditing:(UITextField *)textField {
    
    BMKGeoCodeSearchOption *option = [[BMKGeoCodeSearchOption alloc]init];
    
    if (textField.text.length == 0) {
        option.address = self.pca_label.text;
    }else{
        option.address = textField.text;
        option.city = self.pca_label.text;
    }
    
    BMKGeoCodeSearch *geo = [[BMKGeoCodeSearch alloc]init];
    
    geo.delegate = self;
    [geo geoCode:option];
    
    [self.params_dic setValue:textField.text forKey:@"address"];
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

//点击 ->使用当前位置
-(void)BMKLocationManager:(BMKLocationManager *)manager didUpdateLocation:(BMKLocation *)location orError:(NSError *)error{
    [manager stopUpdatingLocation];
    
    if (_userLocation == nil) {
        _userLocation = [[BMKUserLocation alloc]init];
    }
    _userLocation.location = location.location;
    
    [self.map_view updateLocationData:_userLocation];
    [self.map_view setCenterCoordinate:location.location.coordinate];
    
    BMKGeoCodeSearch *geocoder = [[BMKGeoCodeSearch alloc]init];
    geocoder.delegate = self;
    BMKReverseGeoCodeSearchOption *option = [[BMKReverseGeoCodeSearchOption alloc]init];
    option.location = location.location.coordinate;
    [geocoder reverseGeoCode:option];
    
    [self.params_dic setValue:@(location.location.coordinate.latitude) forKey:@"latitude"];
    [self.params_dic setValue:@(location.location.coordinate.longitude) forKey:@"longitude"];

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

- (void)onGetReverseGeoCodeResult:(BMKGeoCodeSearch *)searcher result:(BMKReverseGeoCodeSearchResult *)result errorCode:(BMKSearchErrorCode)error{
    
    BMKAddressComponent *info = result.addressDetail;
    
    self.pca_label.text = [NSString stringWithFormat:@"%@ %@ %@",info.province, info.city, info.district];
    self.address_field.text = [NSString stringWithFormat:@"%@ %@",info.streetName, info.streetNumber];
    
    [self.params_dic setValue:info.province forKey:@"province"];
    [self.params_dic setValue:info.city forKey:@"city"];
    [self.params_dic setValue:info.district forKey:@"area"];
    
    [self.params_dic setValue:self.address_field.text forKey:@"address"];
}

- (void)onGetGeoCodeResult:(BMKGeoCodeSearch *)searcher result:(BMKGeoCodeSearchResult *)result errorCode:(BMKSearchErrorCode)error{
    
    [self.map_view setCenterCoordinate:result.location];
    [self.params_dic setValue:@(result.location.latitude) forKey:@"latitude"];
    [self.params_dic setValue:@(result.location.longitude) forKey:@"longitude"];
}

-(BMKLocationManager *)thirdManager{
    if (_thirdManager == nil) {
        //初始化实例
        _thirdManager = [[BMKLocationManager alloc] init];
        //设置delegate
        _thirdManager.delegate = self;
        //设置返回位置的坐标系类型
        _thirdManager.coordinateType = BMKLocationCoordinateTypeBMK09LL;
        //设置距离过滤参数
        _thirdManager.distanceFilter = kCLDistanceFilterNone;
        //设置预期精度参数
        _thirdManager.desiredAccuracy = kCLLocationAccuracyBest;
        //设置应用位置类型
        _thirdManager.activityType = CLActivityTypeAutomotiveNavigation;
        //设置是否自动停止位置更新
        _thirdManager.pausesLocationUpdatesAutomatically = NO;
        //设置位置获取超时时间
        _thirdManager.locationTimeout = 10;
        //设置获取地址信息超时时间
        _thirdManager.reGeocodeTimeout = 10;
         
        [_thirdManager startUpdatingLocation];
        [_thirdManager startUpdatingHeading];
    }
    return _thirdManager;
}

- (IBAction)modifyGps:(id)sender {
        
    UINavigationController *root = (id)UIApplication.sharedApplication.keyWindow.rootViewController;
    UIViewController *navi = root.visibleViewController;
    
    LocationPickController *vc = [[LocationPickController alloc]init];
    
    vc.completion = ^(BMKPoiInfo * _Nonnull poi) {
        
    };
    [navi.navigationController pushViewController:vc animated:YES];
}

@end
