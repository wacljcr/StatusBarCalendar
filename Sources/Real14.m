d.text=[NSString stringWithFormat:@"硬盘 %.1fG 已用 · 剩 %.1fG",total-free,free];
d.font=[UIFont systemFontOfSize:10];
[self addSubview:d];
UIView *bar=[[UIView alloc]initWithFrame:CGRectMake(10,y+21,w-20,4)];
bar.backgroundColor=UIColor.systemGray4Color;
[self addSubview:bar];
UIView *fill=[[UIView alloc]initWithFrame:CGRectMake(0,0,(w-20)*pct,4)];
