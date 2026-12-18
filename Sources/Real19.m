SCPanel *p=[[SCPanel alloc]initWithFrame:CGRectMake(0,0,340,400)];
scWindow=scene?[[UIWindow alloc]initWithWindowScene:scene]:[[UIWindow alloc]initWithFrame:UIScreen.mainScreen.bounds];
scWindow.frame=UIScreen.mainScreen.bounds;
scWindow.windowLevel=UIWindowLevelStatusBar+20;
scWindow.backgroundColor=UIColor.clearColor;
scWindow.rootViewController=[UIViewController new];
[scWindow.rootViewController.view addSubview:p];
