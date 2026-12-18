CGFloat cx=[u[@"cx"] doubleValue],cy=[u[@"cy"] doubleValue];
p.center=(cx>0&&cy>0)?CGPointMake(cx,cy):CGPointMake(178,254);
p.transform=CGAffineTransformMakeScale(scale,scale);
scWindow.hidden=NO;
scFetchWeather();
});
}
static void scEvent(UIEvent *e){if(e.type!=UIEventTypeTouches||scWindow)return;
UITouch *t=e.allTouches.anyObject;
if(t.phase!=UITouchPhaseBegan)return;
CGPoint p=[t locationInView:nil];
