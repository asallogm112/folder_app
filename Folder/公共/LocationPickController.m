//
//  LocationPickController.m
//  Folder
//
//  Created by chen on 2020/4/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "LocationPickController.h"
#import "PoiListCell.h"
#import <CoreLocation/CoreLocation.h>

#import <BaiduMapAPI_Map/BMKMapComponent.h> 
#import <BaiduMapAPI_Base/BMKBaseComponent.h>
#import <BaiduMapAPI_Search/BMKSearchComponent.h>
#import <BMKLocationKit/BMKLocationManager.h>
#import "Toast.h"


@interface LocationPickController ()<UITableViewDataSource,UITableViewDelegate,BMKLocationManagerDelegate
                                ,BMKPoiSearchDelegate,BMKMapViewDelegate,CLLocationManagerDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (nonatomic, strong) NSArray *poi_array;
@property (nonatomic, strong) BMKLocationManager *locationManager;

@property (nonatomic, strong) BMKPoiSearch *searchApi;

@property (nonatomic, assign) NSInteger selectIndex;

@property (weak, nonatomic) IBOutlet BMKMapView *map_view;
@property (weak, nonatomic) IBOutlet UIImageView *pin_image;
@property (nonatomic, strong) BMKUserLocation *user_location;

@property(nonatomic, strong) CLLocationManager *requestManager;

@end

@implementation LocationPickController

- (void)viewDidLoad {
    [super viewDidLoad];
      
    _searchApi = [[BMKPoiSearch alloc] init];
    _searchApi.delegate = self;
    BMKPoiInfo *in;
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
    self.map_view.zoomLevel = 17; //TODO
    
    [self.tableview registerNib:[UINib nibWithNibName:@"PoiListCell" bundle:nil] forCellReuseIdentifier:@"PoiListCell"];
     
    [self authorizationStatus];
     
    self.selectIndex = -1;
}

-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.map_view viewWillAppear];
}

-(void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.map_view viewWillDisappear];
}

-(void)authorizationStatus{
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    
    if (status == kCLAuthorizationStatusAuthorizedAlways || status == kCLAuthorizationStatusAuthorizedWhenInUse) {
        
        [self.locationManager startUpdatingLocation];
        [self.locationManager startUpdatingHeading];
        
    }else if (status == kCLAuthorizationStatusNotDetermined){
        
        self.requestManager = [[CLLocationManager alloc]init];
        self.requestManager.delegate = self;
        [self.requestManager requestWhenInUseAuthorization];
        [self.requestManager requestAlwaysAuthorization];
        
    }else{
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"提示" message:@"未打开相册权限,请授权" preferredStyle:(UIAlertControllerStyleAlert)];
        [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
            
            [Toast showWithText:@"未授权相册权限" inView:nil];
            [self dismissVC:nil];
        }]];
        [alert addAction:[UIAlertAction actionWithTitle:@"去设置" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
        }]];
        [self presentViewController:alert animated:YES completion:nil];
    }
}
 
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.poi_array.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    PoiListCell *cell=[tableView dequeueReusableCellWithIdentifier:@"PoiListCell"];
    
    BMKPoiInfo *poi = self.poi_array[indexPath.row];
    cell.title_label.text=poi.name;
    cell.sub_label.text=[NSString stringWithFormat:@"%@%@%@%@",poi.province,poi.city,poi.area,poi.address];
    
    if (self.selectIndex == indexPath.row) {
        cell.accessoryType = UITableViewCellAccessoryCheckmark;
    }else{
        cell.accessoryType = UITableViewCellAccessoryNone;
    }
    
    return cell;
}
 
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    self.selectIndex = indexPath.row;
    [tableView reloadData];
}

- (void)BMKLocationManager:(BMKLocationManager * _Nonnull)manager
          didUpdateHeading:(CLHeading * _Nullable)heading{
    
    if (self.user_location == nil) {
        self.user_location = [[BMKUserLocation alloc]init];
    }
    self.user_location.heading = heading;
    [self.map_view updateLocationData:self.user_location];
}

- (void)BMKLocationManager:(BMKLocationManager * _Nonnull)manager didUpdateLocation:(BMKLocation * _Nullable)location orError:(NSError * _Nullable)error{
    
    [manager stopUpdatingLocation];
    
    CLLocation *cl_location = location.location;
     
    if (self.user_location == nil) {
        self.user_location = [[BMKUserLocation alloc]init];
    }
    self.user_location.location = cl_location;
    [self.map_view updateLocationData:self.user_location];
    [self.map_view setCenterCoordinate:cl_location.coordinate animated:YES];

    BMKPOINearbySearchOption *req = [[BMKPOINearbySearchOption alloc]init];
    req.keywords = @[@"店铺",@"建筑",@"商铺",@"小区",@"楼房"];
    req.location = cl_location.coordinate;
    req.pageSize = 40;
    [self.searchApi poiSearchNearBy:req];
}

- (void)mapView:(BMKMapView *)mapView regionDidChangeAnimated:(BOOL)animated reason:(BMKRegionChangeReason)reason{
    if (reason == BMKRegionChangeReasonGesture) {
          
        [UIView animateWithDuration:0.2 animations:^{
            
            self.pin_image.transform = CGAffineTransformMakeTranslation(0, -20);
            
        } completion:^(BOOL finished) {
            [UIView animateWithDuration:0.2 animations:^{
                self.pin_image.transform = CGAffineTransformIdentity;
            }];
        }];
        
        CLLocationCoordinate2D center = mapView.region.center;
          
        BMKPOINearbySearchOption *req = [[BMKPOINearbySearchOption alloc]init];
        req.keywords = @[@"店铺",@"建筑",@"商铺",@"小区",@"楼房"];
//        req.keywords = @[@"建筑",@"楼房"];
        req.location = center;
        req.location = CLLocationCoordinate2DMake(31.782507,119.964665);
        req.pageSize = 20;
        [self.searchApi poiSearchNearBy:req];
    }
}

- (void)onGetPoiResult:(BMKPoiSearch*)searcher result:(BMKPOISearchResult*)poiResult errorCode:(BMKSearchErrorCode)errorCode{

    _poi_array = poiResult.poiInfoList;
    [self.tableview reloadData];
}

- (IBAction)apply:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
    if (self.completion && self.selectIndex >= 0) {
        self.completion(self.poi_array[self.selectIndex]);
    }
}

- (IBAction)dismissVC:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}
@end
