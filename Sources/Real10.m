[[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(scWeatherChanged) name:@"SCWeatherChanged" object:nil];
}return self;
}
-(void)dealloc{[[NSNotificationCenter defaultCenter]removeObserver:self];
}
-(void)scWeatherChanged{[self build];
}
-(void)scClose{scWindow.hidden=YES;
scWindow=nil;
}
-(void)build{for(UIView *v in [self.subviews copy])[v removeFromSuperview];
CGFloat w=self.bounds.size.width;
