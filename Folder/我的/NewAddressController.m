//
//  NewAddressController.m
//  Folder
//
//  Created by chen on 2021/4/22.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "NewAddressController.h"
#import "LocationPickerController.h"
#import "OkHttp.h"

@interface NewAddressController ()<UIScrollViewDelegate,UITextViewDelegate>

@property (weak, nonatomic) IBOutlet UITextField *name_field;
@property (weak, nonatomic) IBOutlet UITextField *phone_field;

@property (weak, nonatomic) IBOutlet UIButton *area_btn;
@property (weak, nonatomic) IBOutlet UITextView *detail_field;

@property (weak, nonatomic) IBOutlet UILabel *placeholder;
@property (weak, nonatomic) IBOutlet UIButton *clear_btn;

@property (nonatomic, strong) BMKPoiInfo *selectedPOI;
@end

@implementation NewAddressController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.detail_field.textContainerInset = UIEdgeInsetsMake(0, 0, 0, 25);
    
    [self.detail_field addObserver:self forKeyPath:@"text" options:NSKeyValueObservingOptionNew context:nil];
    
    if (self.address_id) {
        [self fetch_adta];
    }
}

-(void)fetch_adta{
    [OkHttp GET:@"user/express_address_item" parameters:@{@"address_id":self.address_id} success:^(id  _Nonnull json) {
        
        NSDictionary *dic = json[@"data"];
        self.name_field.text = dic[@"name"];
        self.phone_field.text = dic[@"phone"];
        
        NSString *address = [NSString stringWithFormat:@"%@%@%@%@",dic[@"province"],dic[@"city"],dic[@"area"],dic[@"street"]];
        self.area_btn.titleLabel.text = address;
        [self.area_btn setTitle:address forState:(UIControlStateNormal)];
        self.detail_field.text = dic[@"detail"];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string{
     
    NSString *text = textField.text;
    if ([@"" isEqualToString:string]) { //是删除键
        
        if ([text hasSuffix:@" "]) {
            textField.text = [text stringByReplacingCharactersInRange:NSMakeRange(text.length -1, 1) withString:@""];
        }
        return YES;
    }
    if (textField == self.phone_field) {
        if (text.length == 3) {
            textField.text = [text stringByAppendingString:@" "];
        }else if (text.length == 8){
            textField.text = [text stringByAppendingString:@" "];
        }else if (text.length >= 13) {
            return NO;
        }
    }
    return YES;
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    
    [textField resignFirstResponder];
    return YES;
}

-(void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context{
    
    if (self.detail_field.text.length > 0) {
        self.placeholder.hidden = YES;
        self.clear_btn.hidden = NO;
    }else{
        self.placeholder.hidden = NO;
        self.clear_btn.hidden = YES;
    }
}

-(void)textViewDidChange:(UITextView *)textView{
    
    if (self.detail_field.text.length > 0) {
        self.placeholder.hidden = YES;
        self.clear_btn.hidden = NO;
    }else{
        self.placeholder.hidden = NO;
        self.clear_btn.hidden = YES;
    }
}

- (IBAction)clear_address:(id)sender {
    self.detail_field.text = @"";
    self.clear_btn.hidden = YES;
}

- (IBAction)selectCity:(id)sender {
    LocationPickerController *vc = [[LocationPickerController alloc]init];
    vc.modalPresentationStyle = UIModalPresentationFullScreen;
    
    vc.completion = ^(BMKPoiInfo * _Nonnull poi) {
        
        self.selectedPOI = poi;
        
        NSString *province = self.selectedPOI.province;
        NSString *city = self.selectedPOI.city;
        NSString *area = self.selectedPOI.area;
        
        NSString *prov_city_area = [NSString stringWithFormat:@"%@%@%@",province,city,area];
        [self.area_btn setTitle:prov_city_area forState:(UIControlStateNormal)];
        
        [self.area_btn setTitleColor:[UIColor blackColor] forState:(UIControlStateNormal)];
        
        NSString *address = self.selectedPOI.address;
        NSString *name = self.selectedPOI.name;
        
        self.detail_field.text = [NSString stringWithFormat:@"%@ %@",address,name];
    };
    [self presentViewController:vc animated:YES completion:nil];
}

- (IBAction)doApply:(id)sender {
    
    NSString *name = self.name_field.text;
    NSString *phone = self.phone_field.text;
    
    
    NSString *province = self.selectedPOI.province;
    NSString *city = self.selectedPOI.city;
    NSString *area = self.selectedPOI.area;
    
    NSString *detail = self.detail_field.text;

    NSMutableDictionary *params = @{}.mutableCopy;
    
    if (self.address_id) {
        [params setValue:self.address_id forKey:@"address_id"];
    }
    
    [params setValue:name forKey:@"name"];
    [params setValue:phone forKey:@"phone"];
    
    [params setValue:province forKey:@"province"];
    [params setValue:city forKey:@"city"];
    [params setValue:area forKey:@"area"];
    [params setValue:detail forKey:@"detail"];
    
    [OkHttp POST:@"user/create_or_update_address" parameters:params success:^(id  _Nonnull json) {
        
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self.view endEditing:YES];
}

-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    [scrollView endEditing:YES];
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
@end
