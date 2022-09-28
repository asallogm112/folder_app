//
//  LocationPickerController.m
//  Folder
//
//  Created by chen on 2020/4/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "LocationPickerController.h"
#import "PoiListCell.h"
#import <CoreLocation/CoreLocation.h>

#import <BaiduMapAPI_Map/BMKMapComponent.h> 
#import <BaiduMapAPI_Base/BMKBaseComponent.h>
#import <BaiduMapAPI_Search/BMKSearchComponent.h>
#import <BMKLocationKit/BMKLocationManager.h>
#import "Toast.h"


@interface LocationPickerController ()<UITableViewDataSource,UITableViewDelegate,BMKLocationManagerDelegate
                                ,BMKPoiSearchDelegate,BMKMapViewDelegate,CLLocationManagerDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (nonatomic, strong) NSArray *poi_array;
@property (nonatomic, strong) BMKLocationManager *thirdManager;

@property (nonatomic, strong) BMKPoiSearch *searchApi;

@property (nonatomic, assign) NSInteger selectIndex;

@property (weak, nonatomic) IBOutlet BMKMapView *map_view;
@property (weak, nonatomic) IBOutlet UIImageView *pin_image;
@property (nonatomic, strong) BMKUserLocation *user_location;

@property(nonatomic, strong) CLLocationManager *requestManager;
@property (weak, nonatomic) IBOutlet UITextField *text_field;

@end

@implementation LocationPickerController

- (void)viewDidLoad {
    [super viewDidLoad];
      
    _searchApi = [[BMKPoiSearch alloc] init];
    _searchApi.delegate = self;
    
    [self.tableview registerNib:[UINib nibWithNibName:@"PoiListCell" bundle:nil] forCellReuseIdentifier:@"PoiListCell"];
    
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

    self.map_view.userTrackingMode = BMKUserTrackingModeHeading;
    self.map_view.mapType = BMKMapTypeStandard;
    self.map_view.delegate = self;
    self.map_view.showsUserLocation = YES;
    self.map_view.rotateEnabled = NO;
    self.map_view.overlookEnabled = NO;
    self.map_view.zoomLevel = 17; //TODO
    
    
    if (self.latitude && self.longitude) {
        [self.map_view setCenterCoordinate:CLLocationCoordinate2DMake(self.latitude, self.longitude) animated:NO];
        [self poiSearchNearBy:CLLocationCoordinate2DMake(self.latitude, self.longitude)];
    }
    
    [self authorizationStatus];
    
    self.selectIndex = 0;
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
        
        if (!self.latitude || !self.longitude) {
            [self.thirdManager startUpdatingLocation];
            [self.thirdManager startUpdatingHeading];
        }
    }else if (status == kCLAuthorizationStatusNotDetermined){
        
        self.requestManager = [[CLLocationManager alloc]init];
        self.requestManager.delegate = self;
        [self.requestManager requestWhenInUseAuthorization];
        
    }else{
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"提示" message:@"未打开相册权限,请授权" preferredStyle:(UIAlertControllerStyleAlert)];
        [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
            
            [Toast showWithText:@"未授予定位权限" inView:nil];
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
    cell.title_label.text = poi.name;
    cell.sub_label.text = [NSString stringWithFormat:@"%@",poi.address];
    
    if (self.selectIndex == indexPath.row) {
        cell.accessoryType = UITableViewCellAccessoryCheckmark;
    }else{
        cell.accessoryType = UITableViewCellAccessoryNone;
    }
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    self.selectIndex = indexPath.row;
    
    BMKPoiInfo *info = self.poi_array[indexPath.row];
    self.text_field.text = info.name;
    [tableView reloadData];
    
    [self.map_view setCenterCoordinate:info.pt animated:YES];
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

    [self poiSearchNearBy:cl_location.coordinate];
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
        [self poiSearchNearBy:center];
    }
}

-(void)poiSearchNearBy:(CLLocationCoordinate2D)location{
    
    BMKPOINearbySearchOption *req = [[BMKPOINearbySearchOption alloc]init];
    req.keywords = @[@"店铺",@"建筑",@"商铺",@"小区",@"楼房",@"酒店"];
    req.location = location;
    req.pageSize = 20;
    [self.searchApi poiSearchNearBy:req];
}

- (void)onGetPoiResult:(BMKPoiSearch*)searcher result:(BMKPOISearchResult*)poiResult errorCode:(BMKSearchErrorCode)errorCode{

    _poi_array = poiResult.poiInfoList;
    [self.tableview reloadData];
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    
    [textField resignFirstResponder];
    return YES;
}

- (IBAction)doApply:(id)sender {
    
    [self dismissVC:nil];
    if (self.completion && self.selectIndex >= 0) {
        BMKPoiInfo *poi = self.poi_array[self.selectIndex];
        if (self.text_field.text.length) {
            poi.name = self.text_field.text;
        }
        self.completion(poi);
    }
}

-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    [self.view endEditing:YES];
}

- (IBAction)locate_to_myself:(id)sender {
    
    [self.thirdManager startUpdatingLocation];
}

- (IBAction)dismissVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
    [self dismissViewControllerAnimated:YES completion:nil];
}
@end
