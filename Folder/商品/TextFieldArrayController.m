//
//  TextFieldArrayController.m
//  Folder
//
//  Created by chen on 2020/5/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "TextFieldArrayController.h"
#import "EditPromotionCell.h"
#import "Toast.h"

@interface TextFieldArrayController ()<UITableViewDataSource,UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, strong) NSMutableArray *array;
@end

@implementation TextFieldArrayController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.array = [NSMutableArray new];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"EditPromotionCell" bundle:nil] forCellReuseIdentifier:@"EditPromotionCell"];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(didTapTableView)];
    [self.tableview addGestureRecognizer:tap];
 
    if (self.title_label_text) {
        self.title_label.text = self.title_label_text;
    }
    
    [self.array addObjectsFromArray:self.title_array];
    
    [self add_item:nil];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.array.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    EditPromotionCell *cell=[tableView dequeueReusableCellWithIdentifier:@"EditPromotionCell"];
    
    cell.input_field.delegate = self;
    cell.input_field.tag = indexPath.row;
    
    cell.input_field.text = self.array[indexPath.row];
    return cell;
}

-(void)textFieldDidEndEditing:(UITextField *)textField{
    NSInteger index = textField.tag;
    NSString *text = textField.text;
     
    [self.array replaceObjectAtIndex:index withObject:text];
}
 
- (IBAction)add_item:(id)sender {
    
    NSInteger count = self.array.count;
    
    [self.array insertObject:@"" atIndex:count];
     
    [self.tableview reloadData];
}

- (IBAction)apply:(id)sender {
    [self.view endEditing:YES];
    
    if (self.callbackBlock) {
        for (NSString *title in self.array) {
            if (title.length == 0) {
                [Toast showWithText:@"请填写信息" inView:self.view];
                return;
            }
        }
        self.callbackBlock(self.array);
    }
    [self popVC:nil];
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self.view endEditing:YES];
}
 
-(void)didTapTableView{
    [self.view endEditing:YES];
}

@end
