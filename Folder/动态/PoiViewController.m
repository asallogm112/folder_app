//
//  PoiViewController.m
//  Folder
//
//  Created by chen on 2020/4/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "PoiViewController.h"
#import "PoiListCell.h"
#import <CoreLocation/CoreLocation.h>

#import <BaiduMapAPI_Map/BMKMapComponent.h> 
#import <BaiduMapAPI_Base/BMKBaseComponent.h>
#import <BaiduMapAPI_Search/BMKSearchComponent.h>

@interface PoiViewController ()<UITableViewDataSource,UITableViewDelegate,CLLocationManagerDelegate,BMKPoiSearchDelegate,BMKMapViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (nonatomic, strong) NSArray *pois;
@property (nonatomic, strong) CLLocationManager *locationManager;

@property (nonatomic, strong) BMKPoiSearch *searchApi;

@property (nonatomic, assign) NSInteger selectIndex;

@property (weak, nonatomic) IBOutlet BMKMapView *map_view;
@property (weak, nonatomic) IBOutlet UIImageView *pin_image;
@property (nonatomic, strong) BMKUserLocation *user_location;

@end

@implementation PoiViewController

- (void)viewDidLoad {
    [super viewDidLoad];
      
    _searchApi = [[BMKPoiSearch alloc] init];
    _searchApi.delegate = self;
    
    _locationManager = [[CLLocationManager alloc]init];
    _locationManager.delegate = self;
    _locationManager.distanceFilter = 50;
    _locationManager.desiredAccuracy = kCLLocationAccuracyBest;
      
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
        
        [self.locationManager requestWhenInUseAuthorization];
        
    }else{
        UIAlertController *alert=[UIAlertController alertControllerWithTitle:@"提示" message:@"未打开相册权限,请授权" preferredStyle:(UIAlertControllerStyleAlert)];
        [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
            [self dismissVC:nil];
        }]];
        [alert addAction:[UIAlertAction actionWithTitle:@"去设置" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
        }]];
        [self presentViewController:alert animated:YES completion:nil];
    }
}
 
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.pois.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    PoiListCell *cell=[tableView dequeueReusableCellWithIdentifier:@"PoiListCell"];
    
    BMKPoiInfo *poi = self.pois[indexPath.row];
    cell.title_label.text=poi.name;
    cell.address_label.text=[NSString stringWithFormat:@"%@%@%@%@",poi.province,poi.city,poi.area,poi.address];
    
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

-(void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status{
    [self authorizationStatus];
}

-(void)locationManager:(CLLocationManager *)manager didUpdateHeading:(CLHeading *)newHeading{
    if (self.user_location == nil) {
        self.user_location = [[BMKUserLocation alloc]init];
    }
    self.user_location.heading = newHeading;
    [self.map_view updateLocationData:self.user_location];
}

-(void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray<CLLocation *> *)pois{
    [manager stopUpdatingLocation];
      
    if (pois.count) { 
        CLLocation *location = pois.firstObject;
        if (self.user_location == nil) {
            self.user_location = [[BMKUserLocation alloc]init];
        }
        self.user_location.location = location;
        [self.map_view updateLocationData:self.user_location];
        [self.map_view setCenterCoordinate:CLLocationCoordinate2DMake(location.coordinate.latitude, location.coordinate.longitude) animated:YES];
 
        BMKPOINearbySearchOption *req = [[BMKPOINearbySearchOption alloc]init];
        req.keywords = @[@"店铺",@"建筑",@"商铺",@"小区",@"楼房"];
        req.location = location.coordinate;
        req.pageSize = 40;
        [self.searchApi poiSearchNearBy:req];
    }
}

-(void)locationManager:(CLLocationManager *)manager didFailWithError:(NSError *)error{
    [manager stopUpdatingLocation];
}

- (void)onGetPoiResult:(BMKPoiSearch*)searcher result:(BMKPOISearchResult*)poiResult errorCode:(BMKSearchErrorCode)errorCode{

    self.pois = poiResult.poiInfoList;
    [self.tableview reloadData];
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
        req.location = center;
        req.pageSize = 40;
        [self.searchApi poiSearchNearBy:req];
    }
}
 
- (IBAction)dismissVC:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)apply:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
    if (self.didSelectPOI && self.selectIndex >= 0) {
        self.didSelectPOI(self.pois[self.selectIndex]);
    }
}
@end
