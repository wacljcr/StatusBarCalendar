[self addSubview:a];
UILabel *b=[[UILabel alloc]initWithFrame:CGRectMake(10+cw*i,y+24,cw,16)];
b.text=v[@"rain"];
b.textColor=scRainColor([v[@"level"] integerValue]);
b.font=[UIFont systemFontOfSize:9];
[self addSubview:b];
}}
-(void)scPinch:(UIPinchGestureRecognizer*)g{if(g.state==1||g.state==2){self.scale=MAX(.7,MIN(1.5,self.scale*g.scale));
g.scale=1;
self.transform=CGAffineTransformMakeScale(self.scale,self.scale);
