//
//  TextViewController.m
//  Folder
//
//  Created by chen on 2021/1/9.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "TextViewController.h"
#import "Toast.h"

@interface TextViewController ()
@property (weak, nonatomic) IBOutlet UITextView *input_field;
@property (weak, nonatomic) IBOutlet UILabel *title_label;

@end

@implementation TextViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.input_field.text = self.inputted_text;
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self.input_field becomeFirstResponder];
}

- (IBAction)apply:(id)sender {
    
    NSString *text = self.input_field.text;
    if (text.length == 0) {
        [Toast showWithText:@"简介不能为空" inView:self.view];
    }else{
        if (self.callbackBlock) {
            self.callbackBlock(text);
        }
        [self.navigationController popViewControllerAnimated:YES];
    }
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}

@end
