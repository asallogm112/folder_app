//
//  ReportFeedbackController.m
//  Folder
//
//  Created by chen on 2020/12/31.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ReportFeedbackController.h"
#import "ReportInputCell.h"
#import "ReportMediaCell.h"
#import "HttpClient.h"

@interface ReportFeedbackController ()<UITableViewDataSource,UITableViewDelegate>
@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet UILabel *title_label;

@property (strong, nonatomic) UITextView *text_view;
@property (strong, nonatomic) UITextField *phone_field;

@end

@implementation ReportFeedbackController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"ReportInputCell" bundle:nil] forCellReuseIdentifier:@"ReportInputCell"];

    [self.tableview registerNib:[UINib nibWithNibName:@"ReportMediaCell" bundle:nil] forCellReuseIdentifier:@"ReportMediaCell"];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return 1;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    ReportInputCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ReportInputCell"];
    
    self.text_view = cell.text_view;
    self.phone_field = cell.phone_field;

    return cell;
}

-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    [self.view endEditing:YES];
}

- (IBAction)apply:(id)sender {
    
    NSString *content = self.text_view.text;
    
    if (content.length < 5) {
        [Toast showWithText:@"描述内容不能少于5个字" inView:self.view];
        return;
    }
    NSString *phone = self.phone_field.text;
    
    NSMutableDictionary *params = @{}.mutableCopy;
        
    [params setValue:content forKey:@"content"];
    [params setValue:phone forKey:@"phone"];
    
    NSString *api;
    
    if (self.params_dic) {
        
        [params addEntriesFromDictionary:self.params_dic];
        api = @"report";
    }else{
        
        api = @"feedback";
    }
    
    [HttpClient POST:api parameters:params success:^(id  _Nonnull json) {
        
        dispatch_time_t time = dispatch_time(DISPATCH_TIME_NOW, 0.5 * NSEC_PER_SEC);
        dispatch_after(time, dispatch_get_main_queue(), ^{
            [self.navigationController popViewControllerAnimated:YES];
        });
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
@end
