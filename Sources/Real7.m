NSDictionary *v=@{@"name":l[@"name"]?:@"地点",@"emoji":scEmoji(rt[@"skycon"]?:@"CLEAR_DAY"),@"level":@(lv),@"rain":lv?(lv==1?@"小雨":lv==2?@"中雨":@"大雨/暴雨"): @""};
dispatch_async(dispatch_get_main_queue(),^{[scWeather addObject:v];
[[NSNotificationCenter defaultCenter]postNotificationName:@"SCWeatherChanged" object:nil];
});
}]resume];
}}

@interface SCPanel:UIView
@property CGFloat scale;
@property CGPoint dragStart,centerStart;
