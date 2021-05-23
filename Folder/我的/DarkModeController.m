//
//  DarkModeController.m
//  Folder
//
//  Created by chen on 2021/5/19.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "DarkModeController.h"
#import "PoiListCell.h"

@interface DarkModeController ()<UITableViewDataSource,UITableViewDelegate>
@property (weak, nonatomic) IBOutlet UITableView *tableview;

@end

@implementation DarkModeController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"PoiListCell" bundle:nil] forCellReuseIdentifier:@"PoiListCell"];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return 3;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    UIWindow *keyWindow = UIApplication.sharedApplication.keyWindow;
    
    PoiListCell *cell=[tableView dequeueReusableCellWithIdentifier:@"PoiListCell"];

    if (indexPath.row == 0) {
        
        cell.title_label.text = @"跟随系统";
        cell.sub_label.text = @"将跟随系统开启或关闭暗黑模式";
        
    }else if (indexPath.row == 1) {
        
        cell.title_label.text = @"关闭";
        cell.sub_label.text = @"暗黑模式";
        
    }if (indexPath.row == 2) {
        
        cell.title_label.text = @"开启";
        cell.sub_label.text = @"暗黑模式";
    }
   
    UITraitCollection *traitCollection = keyWindow.traitCollection;
    
    if (@available(iOS 12.0, *)) {
        
        UIUserInterfaceStyle userInterfaceStyle = traitCollection.userInterfaceStyle;
        
        if (userInterfaceStyle == indexPath.row) {
            cell.accessoryType = UITableViewCellAccessoryCheckmark;
        }else{
            cell.accessoryType = UITableViewCellAccessoryNone;
        }
    } else {
        // Fallback on earlier versions
    }
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    UIWindow *keyWindow = UIApplication.sharedApplication.keyWindow;
    
    if (indexPath.row == 0) {
         
        if (@available(iOS 13.0, *)) {
            keyWindow.overrideUserInterfaceStyle = UIUserInterfaceStyleUnspecified;
        } else {
            // Fallback on earlier versions
        }
        
    }else if (indexPath.row == 1) {
        
        if (@available(iOS 13.0, *)) {
            keyWindow.overrideUserInterfaceStyle = UIUserInterfaceStyleLight;
        } else {
            // Fallback on earlier versions
        }
        
    }else if (indexPath.row == 2) {
        
        if (@available(iOS 13.0, *)) {
            keyWindow.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
        } else {
            // Fallback on earlier versions
        }
    }
    [tableView reloadData];
}

-(void)tableView:(UITableView *)tableView didDeselectRowAtIndexPath:(NSIndexPath *)indexPath{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

@end
