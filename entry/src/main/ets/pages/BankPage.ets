import { EditableLeftIconType,AlertDialog,promptAction, router } from '@kit.ArkUI'
import axios, { AxiosError, AxiosResponse } from '@ohos/axios'
import { SellersModel } from '../model/SellerModel'

const API_BASE_URL = "http://192.168.139.61:8080/springboot";  // 将接口路径配置为常量

// 文本超出时的统一样式处理
@Extend(Text)
function ellipsisTextOverFlow(line: number = 2) {
  .textOverflow({ overflow: TextOverflow.Ellipsis })
  .maxLines(line)
}

interface SellerRequestParams {
  page: number;
  pageSize: number;
}

@Entry
@Component
struct BankPage {

  @State private assetAmount: string = '* * * * * *';  // 初始资产显示为 '*****'
  @State private isAssetVisible: boolean = false; // 是否显示资产，初始为隐藏
  @State private eyeIcon: string = 'app.media.biyan';  // 眼睛图标，初始为闭眼状态（本地图片路径）

  // 切换资产显示状态
  toggleAssetVisibility() {
    this.isAssetVisible = !this.isAssetVisible;
    this.assetAmount = this.isAssetVisible ? '1,800.00' : '* * * * * *'; // 根据状态切换资产显示
    // 根据状态切换眼睛图标路径
    this.eyeIcon = this.isAssetVisible ? 'app.media.zhengyan' : 'app.media.biyan'; // 假设 `45` 是睁眼图标的路径
  }

  dialogControllerConfirm: CustomDialogController = new CustomDialogController({
    builder: AlertDialog({
      content: '业绩基准不代表未来表现和实际收益。丰润安心高评级26：业绩比较基准不是预期收益率，不代表产品的未来表现和实际收益，不构成对产品收益的承诺。产品不低于80%的资金投资于存款、债券等固定收益类资产，业绩比较基准参考中债新综合指数，考虑期限收益、资本利得收益、产品费用等因素，并结合产品投资策略进行测算，确定本理财产品业绩比较基准。增盈370天1号：业绩比较基准不代表产品的未来表现和实际收益。以产品投资不低于80%固定收益类资产、合计0%-20%权益类资产和商\'品及金融衍生品类资产为例，考虑期限收益、资本利得收益、产品费用等因素，并结合产品投资策略进行测算，得出本理财产品业绩比较基准。\n',
      secondaryButton: {
        value: '确认',
        role: ButtonRole.ERROR,
        action: () => {
          console.info('Callback when the second button is clicked')
        }
      },
    }),
  })

  @State private sellers: SellersModel[] = [];  // 存储商品列表
  @State private isLoading: boolean = false;      // 是否正在加载
  @State private page: number = 1;                 // 当前页数
  @State private pageSize: number = 5;             // 每页显示的条数（初始为 5）
  @State private hasMoreData: boolean = true;      // 是否还有更多数据
  @State private loadMessage: string = '';         // 触底时显示的消息

  // 获取后端基金数据
  async getSellers() {
    this.isLoading = true; // 设置加载状态
    this.loadMessage = '正在加载商品信息...'; // 显示加载中的消息

    try {
      // 拼接分页条件
      const params: SellerRequestParams = {
        page: this.page,
        pageSize: this.pageSize
      };

      // 使用常量 API_BASE_URL 来配置请求 URL
      const response: AxiosResponse<SellersModel[]> = await axios.get(`${API_BASE_URL}/sellersList`, { params });

      if (response.data.length < this.pageSize) {
        this.hasMoreData = false;  // 没有更多数据
        this.loadMessage = '没有更多商品信息了。'; // 显示没有更多数据的消息
      } else {
        this.hasMoreData = true;  // 还有更多数据
      }

      // 将获取到的基金数据追加到现有数据中
      if (this.page === 1) {
        this.sellers = response.data;  // 如果是第一页，直接替换数据
      } else {
        this.sellers = this.sellers.concat(response.data);  // 追加数据
      }
    } catch (error) {
      if (error.response) {
        promptAction.showToast({ message: '服务器错误，请稍后再试', duration: 3000 });
      } else if (error.request) {
        promptAction.showToast({ message: '请求失败，请检查网络连接', duration: 3000 });
      } else {
        promptAction.showToast({ message: '网络错误，未能加载数据', duration: 3000 });
      }
    } finally {
      this.isLoading = false;  // 无论请求成功与否，结束加载状态
    }
  }

  // 初始化数据
  init() {
    setTimeout(() => {
      this.getSellers(); // 初始加载基金数据
    }, 500);
  }

  aboutToAppear(): void {
    this.init();
  }

  // 加载更多视图
  @Builder
  getLoadMoreView() {
    Row() {
      if (this.isLoading) {
        Row({ space: 8 }) {
          LoadingProgress()
            .width(30)
            .height(30)
            .color(Color.Orange)
          Text(this.loadMessage)
            .fontSize(14)
        }
      } else if (!this.hasMoreData) {
        Text(this.loadMessage)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.Grey)
      } else {
        Text("上滑加载更多")
          .fontSize(14)
          .fontColor(Color.Blue)
      }
    }
    .height(60)
    .width('100%')
    .justifyContent(FlexAlign.Center)
  }

  @State selectedIndex: number = 0

  @Builder
  myBuilder(itemIndex:number,title:string,img:ResourceStr,selImg:ResourceStr){
    Column(){
      Image(itemIndex == this.selectedIndex ? selImg :img)
        .width(30)
      Text(title)
        .foregroundColor(itemIndex == this.selectedIndex ? "#9a8e82" :Color.Black)
    }

  }

  build() {
    Tabs({barPosition:BarPosition.End}){
      TabContent(){
        Stack({
          alignContent: Alignment.Bottom
        }) {
          //1，主体展示区域
          Stack({ alignContent: Alignment.Top }) {
            //1.搜索栏
            Row() {
              //左
              Image($r("app.media.saoma"))
                .width(30)
                .fillColor("#fff")
              //中
              Row() {
                Image($r("app.media.sousuo"))
                  .width(20)
                  .fillColor("#fff")
                  .margin({
                    left: 10,
                    right: 5
                  })
                Text("家校有招")
                  .layoutWeight(1)
                  .fontColor("#fff")
              }
              .height(32)
              .layoutWeight(1)
              .backgroundColor('#FE5960')
              .border({
                color:"#fff1f0f0",
                width:1
              })
              .borderRadius(20)
              .margin({
                left: 25,
                right: 25
              })

              //右
              Image($r("app.media.kefu"))
                .width(25)
                .fillColor("#fff")
              Image($r("app.media.xiaoxi"))
                .width(25)
                .fillColor("#fff")
                .margin({
                  left:20
                })
            }
            .width("100%")
            .height(60)
            .backgroundColor("#FE5960")
            .zIndex(2)
            .padding({
              left: 10,
              right: 10
            })

            //1.1头部搜索结束

            Scroll() {
              Column() {
                //4、Top 快捷按钮区域开始
                Row() {
                  Column() {
                    Image($r("app.media.chaochaobao"))
                      .width(36)
                      .fillColor("#fff")
                    Text("朝朝宝")
                      .padding({
                        top:10
                      })
                      .fontColor("#fff")
                  }
                  .layoutWeight(1)

                  Column() {
                    Image($r("app.media.jieqian2"))
                      .width(36)
                      .fillColor("#fff")
                    Text("借钱")
                      .padding({
                        top:10
                      })
                      .fontColor("#fff")
                  }
                  .layoutWeight(1)

                  Column() {
                    Image($r("app.media.zhuanzhang2"))
                      .width(36)
                      .fillColor("#fff")
                    Text("转账")
                      .padding({
                        top:10
                      })
                      .fontColor("#fff")
                  }
                  .layoutWeight(1)

                  Column() {
                    Image($r("app.media.zhanghuzonglan"))
                      .width(36)
                      .fillColor("#fff")
                    Text("账户总览")
                      .padding({
                        top:10
                      })
                      .fontColor("#fff")
                  }
                  .layoutWeight(1)

                }
                .backgroundColor("#FE5960")
                .padding({
                  top: 65,
                  bottom: 15
                })

                //4、Top 快捷按钮区域 结束

                Column() {
                  //5.1导航区
                  Column({ space: 10 }) {
                    //第一行
                    Row() {
                      //一个链接 开始
                      Column() {
                        Image($r("app.media.shengqiangxinyongka"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("申请信用卡")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束

                      //一个链接 开始
                      Column() {
                        Image($r("app.media.shourumingxi"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("收支明细")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束

                      //一个链接 开始
                      Column() {
                        Image($r("app.media.tahangzhuanru"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("他行卡转入")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束
                      //一个链接 开始
                      Column() {
                        Image($r("app.media.icon_chengshi"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("城市服务")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束
                      //一个链接 开始
                      Column() {
                        Image($r("app.media.remen"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("热门活动")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束

                    }
                    .margin({
                      top:10,
                      bottom:10
                    })

                    //第二行
                    Row() {
                      //一个链接 开始
                      Column() {
                        Image($r("app.media.daxue"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("我的大学")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束

                      //一个链接 开始
                      Column() {
                        Text(){
                          Span("M")
                            .fontStyle(FontStyle.Italic)
                          Span("+")
                            .fontColor("#FE5960")
                        }
                        .fontSize(13)
                        .position({ x: 27, y: 7})

                        Image($r("app.media.mhuiyua"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("M+会员")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束

                      //一个链接 开始
                      Column() {
                        Image($r("app.media.yingpiao"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("影票")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束
                      //一个链接 开始
                      Column() {
                        Image($r("app.media.zhibo"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("直播")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束
                      //一个链接 开始
                      Column() {
                        Image($r("app.media.gengduo"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("全部")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .onClick(()=>{
                        router.pushUrl({
                          url: 'pages/AllPage',
                        })
                      })

                      .layoutWeight(1)

                      //一个链接 结束

                    }

                    //第三行
                    Flex({ direction: FlexDirection.Row }){
                      Row(){
                        Image($r("app.media.xinfeng"))
                          .width(10)
                          .margin({
                            right:6
                          })
                        Text("通知")
                          .fontSize(10)
                      }
                      .borderRadius(12)
                      .backgroundColor("#F9F9F9")
                      .margin({
                        left:20,
                        right:15,
                        top:2
                      })

                      Text("小招有财：随时准备进场的钱放快赎专区")
                        .fontSize(13)
                    }
                    .margin({
                      top:6
                    })
                    // 3产品区
                    // part1
                    Column(){
                      // 第一行轮播组件
                      Swiper(){
                        Image($r("app.media.jindan"))
                          .borderRadius(10)
                        Image($r("app.media.xianjinhongbao"))
                          .borderRadius(10)
                        Image($r("app.media.jinli"))
                          .borderRadius(10)
                        Image($r("app.media.shengqian"))
                          .borderRadius(10)
                      }
                      .width("100%")
                      .height(100)
                      .padding({
                        left:12,
                        right:12,
                        top:12
                      })
                      .loop(true) // 开启循环
                      .autoPlay(true) // 自动播放
                      //定制小圆点
                      .indicator(
                        Indicator.dot()
                          .itemWidth(8)
                          .itemHeight(8)
                            // .color(Color.White)
                          .selectedItemWidth(8)
                          .selectedItemHeight(8)
                          .selectedColor(Color.White)
                      )
                      // 第二行闪电贷
                      Column(){
                        Row(){
                          Text("闪电贷")
                            .fontColor("#000000")
                            .fontSize(15)
                            .margin({
                              right:5
                            })
                          Text("极速放款")
                            .fontSize(12)
                            .fontColor("#393939")
                        }
                        .margin({
                          top:10,
                          left:-220
                        })
                        Text("最高可借额度")
                          .margin({
                            left:-245,
                            top:10
                          })
                          .fontSize(12)
                          .fontColor("#393939")
                        Flex({direction:FlexDirection.Row}){
                          Text("300,000.00")
                            .margin({
                              left:10,
                              right:135,
                              top:0
                            })
                            .fontFamily("楷体")
                            .fontSize(20)
                            .fontColor("#E74E57")
                          Text("获取额度")
                            .border({
                              color:"#BEBEBE",
                              width:1
                            })
                            .margin({
                              top:-15
                            })
                            .padding({
                              left:10,
                              right:10,
                              top:5,
                              bottom:5
                            })
                            .borderRadius(20)
                            .fontSize(13)
                        }
                        .padding({
                          bottom:10
                        })
                      }
                      .backgroundColor("#fff")
                      .margin({
                        top:15,
                        left:12,
                        right:12
                      })
                      .borderRadius(6)

                      // 第三行财富精选
                      Row(){
                        Text("财富精选")
                          .fontSize(18)
                          .width("100%")
                        Text("更多")
                          .position({x:305,y:3})
                          .fontSize(15)
                          .fontColor("#808080")
                      }
                      .margin({
                        top:20,
                        left:12,
                        right:12,
                        bottom:15
                      })
                      // 第四行各个框框
                      Column(){
                        Flex({direction:FlexDirection.Row}){
                          Text("7天闲钱理财 | 有钱就攒，期满随时可赎")
                            .fontColor("#060202")
                            .fontSize(13)
                            .margin({
                              left:20,
                              right:3
                            })
                          Text("代销")
                            .fontSize(9)
                            .border({
                              color:"#A19694",
                              width:1
                            })
                            .fontColor("#A19694")
                        }
                        .padding({
                          top:15
                        })
                        Flex({direction:FlexDirection.Row}){
                          Column(){
                            Text("2.77%")
                              .fontColor("#CF555A")
                            Text("成立以来年化")
                              .fontSize(11)
                              .padding({
                                top:4,
                                left:20
                              })
                          }
                          .margin({
                            top:15,
                            bottom:15
                          })
                          Column(){
                            Row(){
                              Image($r("app.media.duigou"))
                                .width(10)
                              Text("7日后每天可赎")
                                .fontSize(11)
                                .fontColor("#888888")
                            }
                            Row(){
                              Image($r("app.media.duigou"))
                                .width(10)
                              Text("赎回一般T+1到账")
                                .fontSize(11)
                                .fontColor("#888888")
                            }
                            .margin({
                              left:10,
                              top:4
                            })
                          }
                          .margin({
                            top:18,
                            left:30
                          })
                          Text("去看看")
                            .fontColor("#fff")
                            .border({
                              width:0
                            })
                            .padding({
                              left:15,
                              right:15,
                              top:6,
                              bottom:6
                            })
                            .margin({
                              left:30,
                              top:15
                            })
                            .borderRadius(20)
                            .backgroundColor("#E54B57")

                        }

                      }
                      .linearGradient({
                        // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
                        colors: [
                          [0xFFF2EF, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
                          [0xFFFFFF, 0.8],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
                        ]})
                      .margin({
                        left:12,
                        right:12
                      })
                      .borderRadius(6)

                      Flex({direction:FlexDirection.Row}){
                        Column(){
                          Row(){
                            Text("T+1到账")
                              .fontSize(11)
                              .padding({
                                right:5
                              })
                            Text("代销")
                              .fontSize(9)
                              .border({
                                color:"#A19694",
                                width:1
                              })
                              .fontColor("#A19694")
                          }
                          .padding({
                            top:10,
                            left:15,
                            bottom:8,
                          })
                          Text("3.21%")
                            .padding({
                              bottom:5
                            })
                            .fontColor("#CF555A")
                          Text("7日年化")
                            .padding({
                              bottom:5
                            })
                            .fontSize(11)
                          Text("RI低风险")
                            .fontColor("#C75A69")
                            .backgroundColor("#FFEEE6")
                            .fontSize(10)
                        }
                        .borderRadius(6)
                        .padding({
                          bottom:10,
                          right:20
                        })
                        .layoutWeight(1)
                        .backgroundColor("#fff")
                        .margin({
                          right:10,
                          left:5
                        })

                        Column(){
                          Row(){
                            Text("持有14天")
                              .fontSize(11)
                              .padding({
                                right:5
                              })
                            Text("代销")
                              .fontSize(9)
                              .border({
                                color:"#A19694",
                                width:1
                              })
                              .fontColor("#A19694")
                          }
                          .padding({
                            top:10,
                            left:15,
                            bottom:8,
                          })
                          Text("2.63%")
                            .padding({
                              bottom:5
                            })
                            .fontColor("#CF555A")
                          Text("成立以来年化")
                            .padding({
                              left:12,
                              bottom:5
                            })
                            .fontSize(10)
                          Text("稳健低波")
                            .fontColor("#C75A69")
                            .backgroundColor("#FFEEE6")
                            .fontSize(10)
                        }
                        .borderRadius(6)
                        .padding({
                          bottom:10,
                          right:20
                        })
                        .layoutWeight(1)
                        .backgroundColor("#fff")
                        .margin({
                          right:10,
                          left:5
                        })

                        Column(){
                          Row(){
                            Text("收益确定")
                              .fontSize(11)
                              .padding({
                                right:5
                              })
                          }
                          .padding({
                            top:10,
                            left:1,
                            bottom:8,
                          })
                          Text("2.63%")
                            .padding({
                              bottom:5
                            })
                            .fontColor("#CF555A")
                          Text("可锁年均收益")
                            .padding({
                              left:12,
                              bottom:5
                            })
                            .fontSize(10)
                          Text("保证领取")
                            .fontColor("#C75A69")
                            .backgroundColor("#FFEEE6")
                            .fontSize(10)
                        }
                        .borderRadius(6)
                        .padding({
                          bottom:10,
                          right:20
                        })
                        .layoutWeight(1)
                        .backgroundColor("#fff")
                        .margin({
                          right:10,
                          left:5
                        })
                      }
                      .margin({
                        top:10,
                        left:12,
                        right:12
                      })
                      .borderRadius(6)

                      Flex({ direction: FlexDirection.Row }){
                        Row(){
                          Text("小招")
                            .fontColor("#F9F9F9")
                            .backgroundColor("#EB4956")
                            .fontSize(12)
                        }
                        .borderRadius(12)
                        .backgroundColor("#F9F9F9")
                        .margin({
                          left:15,
                          right:15,
                          top:0
                        })

                        Text("想知道哪些产品适合自己？选小招就对啦~")
                          .fontSize(11)
                      }
                      .padding({
                        top:8,
                        bottom:8
                      })
                      .margin({
                        top:10,
                        left:14,
                        right:14
                      })
                      .backgroundColor("#fff")
                      .borderRadius(6)
                    }

                    // part2
                    Column(){
                      // 特色榜单
                      Column() {
                        Row(){
                          Text("特色榜单")
                            .fontSize(20)
                            .fontWeight(600)
                            .margin({ top: 10, bottom: 10, right:220 })
                          Text("更多")
                            .fontSize(10)
                            .fontWeight(600)
                            .fontColor("#666")
                            .margin({ top: 10, bottom: 10, left:10 })}


                        // 榜单内容
                        Column() {
                          Row() {

                            Text("机构在买")
                              .width(45)
                              .height(45)
                              .fontSize(12)
                              .fontColor("#ff79521b")
                              .backgroundColor("#FFF5E5")
                              .borderRadius(5)
                              .margin({ left: -55 ,bottom:10,top:1})
                              .padding({ left: 7, right: 7, top:7, bottom: 7})
                            Image($r("app.media.jinpai"))
                              .width(20)
                              .height(20)
                              .position({x:-65,y:12})
                            Column() {
                              Text("机构青睐榜")
                                .margin({
                                  left:-60,bottom:5,top:20
                                })
                                .fontSize(16)
                                .fontWeight(500)
                              Text("多达56个FOF基金持有")
                                .fontSize(12)
                                .fontColor("#666")
                                .margin({
                                  left:-20,bottom:10,
                                })

                            }
                            .margin({ left:30,bottom:15})
                          }
                          .margin({
                            left:-60
                          })


                          Row() {
                            Text("业绩前茅")
                              .width(45)
                              .height(45)
                              .fontSize(12)
                              .fontColor("#ff79521b")
                              .backgroundColor("#ffffe5f9")
                              .borderRadius(5)
                              .margin({ left: -30 })
                              .padding({ left: 7, right: 7, top:7, bottom: 7})
                            Image($r("app.media.jinpai"))
                              .width(20)
                              .height(20)
                              .position({x:-40,y:4})
                            Column(){
                              Text("绩优牛基榜")
                                .margin({
                                  left:-65,top:10
                                })
                                .fontSize(16)
                                .fontWeight(500)
                              Text("近1年收益率高达75.81%")
                                .fontSize(12)
                                .fontColor("#666")
                                .margin({top:4,left:1,right:15})
                            }
                            .margin({ left:10,bottom:15})

                          }
                          .margin({
                            left:-50
                          })

                          Row() {
                            Text("择时不愁")
                              .width(45)
                              .height(45)
                              .fontSize(12)
                              .fontColor("#ff1b793d")
                              .backgroundColor("#ffbbd7cd")
                              .borderRadius(5)
                              .margin({ left: -80 ,right:50,top:10})
                              .padding({ left: 7, right: 7, top:7, bottom: 7})
                            Image($r("app.media.jinpai"))
                              .width(20)
                              .height(20)
                              .position({x:-90,y:10})
                            Column(){
                              Text("绩优定投榜")
                                .margin({
                                  left:-95,right:20,top:15
                                })
                                .fontSize(16)
                                .fontWeight(500)


                              Text("近3年收益率高达56.30%")
                                .fontSize(12)
                                .fontColor("#666")
                                .margin({ top: 5,left:-5,right:50 })
                            }
                            .margin({ left:-25,bottom:15,right:-40})
                          }

                        }
                        .borderRadius(5)
                        .backgroundColor("#fffdfcfc")
                        .width(320)
                        .height(230)
                        .padding(10)
                        .borderRadius(10)
                        .margin({ top: 10, right: 10, bottom: 10 })
                      }


                      // 生活特惠
                      Column() {

                        Text("生活特惠")
                          .fontSize(20)
                          .fontWeight(600)
                          .margin({ top: 10, right:230 })

                        // 美食优惠
                        Column() {
                          Column(){
                            Row(){

                              Text("大牌美食")
                                .fontSize(16)
                                .fontWeight(500)
                                .margin({ top: 20, bottom: 10, right:190 })
                                .backgroundColor("#ffa9bee3")

                              Text("更多")
                                .fontSize(10)
                                .fontWeight(500)
                                .fontColor("#666")
                                .margin({ top: 10, bottom: 10, left:10 })}
                          }
                          Row(){
                            Column() {
                              Image($r("app.media.xicha"))
                                .width(50)
                                .height(50)
                                .margin({
                                  bottom:10
                                })
                              Text("喜茶（保定曲…")
                                .fontSize(12)
                                .maxLines(1)
                                .margin({ top: 5 })
                              Row(){
                                Text("28元")
                                  .fontSize(14)
                                  .fontColor("#FE5960")
                                  .padding({
                                    right:5
                                  })
                                Text("30元")
                                  .fontSize(14)
                                  .fontColor("#A2A2A2")
                                  .decoration({
                                    type:TextDecorationType.LineThrough,
                                    color:"#A2A2A2"
                                  })
                              }
                              .margin({ top: 5 })

                            }

                            .margin({ left: 15 })

                            Column(){
                              Image($r("app.media.xingbake"))
                                .width(50)
                                .height(50)
                                .margin({
                                  bottom:10
                                })
                              Text("星巴克（保定…")
                                .fontSize(12)
                                .maxLines(1)
                                .margin({ top: 5 })
                              Row(){
                                Text("37元")
                                  .fontSize(14)
                                  .fontColor("#FE5960")
                                  .padding({
                                    right:5
                                  })
                                Text("50元")
                                  .fontSize(14)
                                  .fontColor("#A2A2A2")
                                  .decoration({
                                    type:TextDecorationType.LineThrough,
                                    color:"#A2A2A2"
                                  })
                              }
                              .margin({ top: 5 })
                            }
                            .alignItems(HorizontalAlign.Center)
                            .margin({ left: 15 })


                            Column() {
                              Image($r("app.media.bishengke"))
                                .width(50)
                                .height(50)
                                .margin({
                                  bottom:10
                                })
                              Text("必胜客（保定…")
                                .fontSize(12)
                                .maxLines(1)
                                .margin({ top: 5 })
                              Row(){
                                Text("10元")
                                  .fontSize(14)
                                  .fontColor("#FE5960")
                                  .padding({
                                    right:5
                                  })
                                Text("23元")
                                  .fontSize(14)
                                  .fontColor("#A2A2A2")
                                  .decoration({
                                    type:TextDecorationType.LineThrough,
                                    color:"#A2A2A2"
                                  })
                              }
                              .margin({ top: 5 })
                            }
                            .alignItems(HorizontalAlign.Center)
                            .margin({ left: 15 })
                          }
                        }
                        .borderRadius(10)
                        .linearGradient({
                          // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
                          colors: [
                            [0xAFDBF5, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
                            [0xffffff, 0.3],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
                          ]
                        })
                        .width(320)
                        .height(180)
                        .margin({
                          left:10,top:20
                        })
                      }
                      //集锦鲤

                      Row(){
                        Column(){
                          Text("集锦鲤")
                            .fontSize(12)
                            .maxLines(1)
                            .margin({
                              top:10, bottom:5,left:-90
                            })
                          Row(){
                            Column(){
                              Text("抽至高188元红包")
                                .fontSize(10)
                                .fontColor("#f7929191")
                                .margin({
                                  bottom:2,left:-25
                                })

                              Text("领取")
                                .border({
                                  width:1
                                })
                                .padding({
                                  right:10,
                                  left:10,
                                  top:5,
                                  bottom:5
                                })
                                .borderRadius(12)
                                .fontSize(12)
                                .margin({
                                  top: 10, bottom:8,left:-60
                                })
                            }
                            .margin({left:25})
                            Image($r("app.media.zhaocaimao"))
                              .width(25)
                              .margin({
                                left:20
                              })

                          }

                        }
                        .borderRadius(10)
                        .backgroundColor("#F6EBE5")
                        .width(150)
                        .height(80)
                        .margin({
                          left:20,top:20
                        })
                        Column(){
                          Text("查看福利")
                            .fontSize(12)
                            .maxLines(1)
                            .margin({
                              top:10, bottom:5,left:-80
                            })
                          Row(){
                            Column(){
                              Text("抽生活好券")
                                .fontSize(10)
                                .fontColor("#f7929191")
                                .margin({
                                  bottom:2,left:-40
                                })

                              Text("领取")
                                .border({
                                  width:1
                                })
                                .padding({
                                  right:10,
                                  left:10,
                                  top:5,
                                  bottom:5
                                })
                                .borderRadius(12)
                                .fontSize(12)
                                .margin({
                                  top: 10, bottom:8,left:-40
                                })
                            }
                            .margin({left:40})
                            Image($r("app.media.fuli"))
                              .width(35)
                              .margin({
                                left:45
                              })

                          }

                        }
                        .borderRadius(10)
                        .backgroundColor("#EBF1ED")
                        .width(150)
                        .height(80)
                        .margin({
                          left:20,top:20
                        })
                        .borderRadius(10)
                        .backgroundColor("#EBF1ED")
                        .width(150)
                        .height(80)
                        .margin({
                          left:20,top:20
                        })
                      }

                    }

                    // part3
                    Column(){
                      Row(){
                        Text("看点情报")
                          .fontSize(20)
                          .fontWeight(FontWeight.Bold)
                          .fontStyle(FontStyle.Italic)
                          .linearGradient({
                            direction:GradientDirection.Right,
                            // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
                            colors: [
                              [0xD5E4F7, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
                              [0xE0D0BF, 0.8],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
                            ]})
                          .margin({
                            left:-50,
                            top:10
                          })
                        Text("洞见趋势 投资有招")
                          .fontSize(15)
                          .fontColor("#838383")
                          .margin({
                            top:10,
                            left:90,
                            right:-30
                          })
                      }
                      .margin({
                        bottom:15
                      })

                      //专题
                      Column(){
                        Row(){
                          Text("专题")
                            .fontSize(10)
                            .backgroundColor("#D4E6FB")
                            .width(30)
                            .height(15)
                            .textAlign(TextAlign.Center)
                            .borderRadius(3)
                            .margin({
                              left:-90
                            })
                          Text("速看!A500详细投资攻略")
                            .fontSize(15)
                            .margin({
                              left:8
                            })
                        }
                        .margin({
                          bottom:10
                        })
                        Text("揭开中证A500的神秘面纱")
                          .fontSize(15)
                          .textAlign(TextAlign.Center)
                          .linearGradient({
                            direction:GradientDirection.Right,
                            // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
                            colors: [
                              [0xD5E4F7, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
                              [0xFDFAF3, 0.8],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
                            ]})
                          .width(300)
                          .height(50)
                          .borderRadius(10)
                          .padding({
                            right:100
                          })
                          .margin({
                            top:10,
                            bottom:10
                          })
                        Text("特色宽基来了!一图读懂中证A500!")
                          .fontSize(15)
                          .textAlign(TextAlign.Center)
                          .linearGradient({
                            direction:GradientDirection.Right,
                            // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
                            colors: [
                              [0xD5E4F7, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
                              [0xFDFAF3, 0.8],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
                            ]})
                          .width(300)
                          .height(50)
                          .borderRadius(10)
                          .padding({
                            right:50
                          })
                          .margin({
                            top:10,
                            bottom:10
                          })
                      }
                      .backgroundColor("#FFFFFF")
                      .width(320)
                      .height(190)
                      .borderRadius(10)
                      .margin({
                        left:12,
                        right:12
                      })
                      .padding({
                        top:15
                      })

                      //话题
                      Column(){
                        Text("话题PK")
                          .fontSize(10)
                          .backgroundColor("#D4E6FB")
                          .width(45)
                          .height(15)
                          .textAlign(TextAlign.Center)
                          .borderRadius(3)
                          .margin({
                            left:-250,
                            bottom:10
                          })
                        Text("你支持调休还是正常放假?")
                          .fontSize(13)
                          .margin({
                            left:-140,
                            bottom:10
                          })
                        Text("585151人参与")
                          .fontSize(10)
                          .fontColor("#C0C0C0")
                          .margin({
                            left:-220,
                            bottom:10
                          })
                        Row(){
                          Button("正常放假")
                            .fontSize(13)
                            .backgroundColor("#E55F5E")
                            .width(150)
                            .padding({
                              right:60
                            })
                          Button("调休")
                            .backgroundColor("#4F97FD")
                            .width(150)
                            .fontSize(13)
                            .padding({
                              left:90
                            })
                          Text(){
                            Span("P")
                              .fontColor("#E55F5E")
                            Span("K")
                              .fontColor("#4F97FD")
                          }
                          .backgroundColor("#ffffff")
                          .borderRadius(30)
                          .fontSize(25)
                          .padding(10)
                          .fontWeight(FontWeight.Bold)
                          .fontStyle(FontStyle.Italic)
                          .position({x:125,y:-3})
                        }
                      }
                      .backgroundColor("#FFFFFF")
                      .width(320)
                      .height(150)
                      .borderRadius(10)
                      .padding({
                        top:15
                      })
                      .margin({
                        top:10,
                        left:12,
                        right:12
                      })

                      //上证指数
                      Column(){
                        Column(){
                          Row(){
                            Text("上证指数")
                              .fontSize(14)
                            Text("3330.73 -1.45%")
                              .fontColor("#28A549")
                              .fontSize(14)
                              .padding({
                                left:7,
                                right:10
                              })
                            Text("已收盘")
                              .fontSize(12)
                              .fontColor("#7C7C7C")
                              .width(45)
                              .textAlign(TextAlign.Center)
                              .backgroundColor("#EEEEEE")

                          }
                          Row(){
                            Image($r("app.media.shangzhengzhishu"))
                              .width(27)
                            Text(" 【猜涨跌】排名")
                              .fontSize(13)
                              .fontColor("#7C7C7C")
                            Text("PK")
                              .fontSize(13)
                              .fontColor("#D64E5C")
                            Text("中")
                              .fontSize(13)
                              .fontColor("#7C7C7C")
                          }
                          .padding({
                            top:8,
                            right:70
                          })

                          Image($r("app.media.dayuhao"))
                            .width(10)
                            .position({x:260,y:22})
                        }
                        .backgroundColor("#FAFAFA")
                        .borderRadius(10)
                        .width(290)
                        .height(75)
                        .padding({
                          right:45,
                          top:15
                        })
                        Row(){
                          Column(){
                            Text("稳健人集合!")
                              .fontSize(13)
                              .fontColor("#F55733")
                              .fontWeight(FontWeight.Bold)

                              .backgroundColor("#FEDED2")
                              .margin({
                                left:-50
                              })
                            Text("稳健圏")
                              .fontSize(12)
                              .margin({
                                left:-85
                              })
                              .padding({top:10})
                            Row(){
                              Image($r("app.media.shangzhengzhishu"))
                                .width(20)
                                .padding({right:5})
                              Text("8.7万人正在讨论")
                                .fontSize(10)
                            }
                            .padding({top:10,right:25})
                          }
                          .padding({
                            top:10
                          })
                          .margin({
                            top:7,
                            right:10
                          })
                          .width(140)
                          .height(80)
                          .borderRadius(10)
                          .backgroundColor("#FEF8F8")

                          Column(){
                            Text("热门板块")
                              .fontSize(13)
                              .fontColor("#F55733")
                              .fontWeight(FontWeight.Bold)

                              .backgroundColor("#FEDED2")
                              .margin({
                                left:-65
                              })
                            Text("传媒")
                              .fontSize(12)
                              .margin({
                                left:-95
                              })
                              .padding({top:10})
                            Image($r("app.media.chuanmei"))
                              .width(50)
                              .position({x:65})
                            Row(){
                              Text("+1% ")
                                .fontSize(11)
                                .fontColor("#D1515B")
                              Text("8.7万人正在讨论")
                                .fontSize(10)
                            }
                            .padding({top:10,right:20})
                          }
                          .padding({
                            top:10
                          })
                          .margin({
                            top:7,

                          })
                          .width(140)
                          .height(80)
                          .borderRadius(10)
                          .backgroundColor("#FEF8F8")


                        }

                        Row(){
                          Column(){
                            Text("同城热议")
                              .fontSize(13)
                              .fontColor("#F55733")
                              .fontWeight(FontWeight.Bold)

                              .backgroundColor("#FEDED2")
                              .margin({
                                left:-70
                              })
                            Text("北京财富圈子")
                              .fontSize(12)
                              .margin({
                                left:-48
                              })
                              .padding({top:10})
                            Row(){
                              Image($r("app.media.shangzhengzhishu"))
                                .width(20)
                                .padding({right:5})
                              Text("574人正在讨论")
                                .fontSize(10)
                            }
                            .padding({top:10,right:28})
                          }
                          .padding({
                            top:10
                          })
                          .margin({
                            top:7,
                            right:10,
                            left:13
                          })
                          .width(140)
                          .height(80)
                          .borderRadius(10)
                          .backgroundColor("#FEF8F8")

                          Column(){
                            Text("备老要趁早")
                              .fontSize(13)
                              .fontColor("#F55733")
                              .fontWeight(FontWeight.Bold)

                              .backgroundColor("#FEDED2")
                              .margin({
                                left:-50
                              })
                            Text("养老总资产🔍")
                              .fontSize(12)
                              .margin({
                                left:-40
                              })
                              .padding({top:10})
                            Text("个人养老金业务将全面实施 税优等配套制度有望优化")
                              .textOverflow({overflow:TextOverflow.Ellipsis})
                              .maxLines(1)
                              .fontSize(10)
                              .padding({top:10,left:12})
                          }
                          .padding({
                            top:10
                          })
                          .margin({
                            top:7,
                            right:10
                          })
                          .width(140)
                          .height(80)
                          .borderRadius(10)
                          .backgroundColor("#FEF8F8")
                        }

                      }
                      .backgroundColor("#FFFFFF")
                      .width(320)
                      .height(280)
                      .borderRadius(10)
                      .padding({
                        top:15
                      })
                      .margin({
                        top:10,
                        left:12,
                        right:12
                      })

                    }

                    // part4
                    Column(){
                      Flex({direction:FlexDirection.Row}){
                        Column(){
                          Row(){
                            Image($r("app.media.reyihuati"))
                              .width(65)
                              .margin({
                                left:-10,
                                right:50
                              })
                            Text("查看更多 >")
                              .fontSize(8)
                              .fontColor("#918A8B")
                              .margin({
                                right:-10,
                                top:5
                              })
                          }
                          .margin({
                            top:5
                          })
                          Column(){
                            Row(){
                              Text("#")
                                .fontWeight(FontWeight.Medium)
                                .fontColor("#EE6B1E")
                                .margin({
                                  left:-8,
                                  right:10
                                })
                              Text("沪指午后回落翻绿！创指跌超2%")
                                .textOverflow({overflow:TextOverflow.Ellipsis})
                                .maxLines(1)
                                .fontSize(13)
                                .lineHeight(15)
                                .fontWeight(FontWeight.Medium)
                            }
                            .margin({
                              top:20
                            })
                            Text("11月18日，A股三大指数午后回落，沪指翻绿，此前一度涨近1.7%；创业板指跌超2%。")
                              .padding({
                                bottom:8
                              })
                              .textOverflow({overflow:TextOverflow.Ellipsis})
                              .maxLines(1)
                              .fontSize(11)
                              .lineHeight(15)
                              .fontColor("#676767")
                              .border({
                                width:{
                                  bottom:1
                                },
                                color:"#ccc"
                              })
                              .margin({
                                top:5
                              })
                            Row(){
                              Text("#")
                                .fontWeight(FontWeight.Medium)
                                .fontColor("#EE6B1E")
                                .margin({
                                  left:-8,
                                  right:10
                                })
                              Text("黄金涨1%收复2600美元！中介6连跌？")
                                .textOverflow({overflow:TextOverflow.Ellipsis})
                                .maxLines(1)
                                .fontSize(13)
                                .lineHeight(15)
                                .fontWeight(FontWeight.Medium)
                            }
                            .margin({
                              top:15
                            })
                            Text("11月18日，连跌6日的COMEX黄金早盘涨逾1%，收复2600美元/盎司关口。机构指出，再通涨交易...")
                              .padding({
                                bottom:8
                              })
                              .textOverflow({overflow:TextOverflow.Ellipsis})
                              .maxLines(1)
                              .fontSize(11)
                              .lineHeight(15)
                              .fontColor("#676767")
                              .border({
                                width:{
                                  bottom:1
                                },
                                color:"#ccc"
                              })
                              .margin({
                                top:5
                              })
                            Row(){
                              Text("#")
                                .fontWeight(FontWeight.Medium)
                                .fontColor("#EE6B1E")
                                .margin({
                                  left:-8,
                                  right:10
                                })
                              Text("市值管理新规来了，如何影响A股？")
                                .textOverflow({overflow:TextOverflow.Ellipsis})
                                .maxLines(1)
                                .fontSize(13)
                                .lineHeight(15)
                                .fontWeight(FontWeight.Medium)
                            }
                            .margin({
                              top:15
                            })
                            Text("11月15日晚间，证监会发布《上市公司监管指引第10号----市值管理》，《指引》共15条...")
                              .padding({
                                bottom:8
                              })
                              .margin({
                                top:5
                              })
                              .textOverflow({overflow:TextOverflow.Ellipsis})
                              .maxLines(1)
                              .fontSize(11)
                              .lineHeight(15)
                              .fontColor("#676767")
                          }
                        }
                        .borderRadius(10)
                        .height(235)
                        .width(450)
                        .padding(12)
                        .linearGradient({
                          // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
                          colors: [
                            [0xFFF3F3, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
                            [0xFFFFFF, 0.2],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
                          ]})
                        .backgroundColor("#fff")
                        .margin({
                          left:10,
                          right:12
                        })
                        Column(){
                          Row(){
                            Image($r("app.media.zhibo"))
                              .width(15)
                              .margin({
                                right:5
                              })
                            Text("直播中")
                              .fontSize(10)
                              .fontColor("#ff929191")
                              .margin({
                                right:40,
                                top:5
                              })
                            Image($r("app.media.guankanrenshu"))
                              .width(20)
                              .margin({
                                top:5
                              })
                            Text("5038")
                              .fontSize(10)
                              .fontColor("#ff929191")
                              .margin({
                                top:5
                              })
                          }
                          Column(){
                            Text("风起半导体设置，如何看后续投资机遇？")
                              .textOverflow({overflow:TextOverflow.Ellipsis})
                              .maxLines(2)
                              .fontSize(11)
                              .lineHeight(25)
                              .margin({
                                top:5,
                                bottom:10
                              })
                            Text("招商基金基金经理 苏燕青")
                              .margin({
                                left:-10
                              })
                              .textOverflow({overflow:TextOverflow.Ellipsis})
                              .maxLines(1)
                              .fontSize(11)
                              .fontColor("#676767")
                              .lineHeight(15)
                            Stack({
                              alignContent:Alignment.Bottom
                            }){
                              Image($r("app.media.zhaoshangjingli"))
                                .width(100)
                                .position({x:40})
                              Image($r("app.media.faxianzhibo"))
                                .width(145)
                                .position({x:-7,y:90})
                            }
                          }
                        }
                        .borderRadius(10)
                        .height(235)
                        .width(400)
                        .padding(8)
                        .backgroundColor("#fff")
                        .margin({
                          right:12,
                          // left:12
                        })
                      }
                      .margin({
                        bottom:10
                      })
                      Column(){
                        Row(){
                          Text("遇到问题")
                            .fontSize(15)
                            .margin({
                              right:170
                            })
                          Text("服务价格")
                            .fontSize(15)
                            .fontColor("#818181")
                            .margin({
                              top:5
                            })
                        }
                        Flex({direction:FlexDirection.Row}){
                          Column(){
                            Text("投诉指南")
                              .fontSize(11)
                              .margin({
                                left:-20,
                                bottom:5
                              })
                            Text("多种投诉渠道")
                              .fontColor("#837E7A")
                              .fontSize(11)
                          }
                          .borderRadius(10)
                          .backgroundColor("#FFF8F5")
                          .padding(10)
                          .width(120)
                          .height(50)
                          .margin({
                            right:10
                          })
                          Column(){
                            Text("小招")
                              .fontSize(11)
                              .margin({
                                left:-45,
                                bottom:5
                              })
                            Text("在线咨询服务")
                              .fontColor("#837E7A")
                              .fontSize(11)
                          }
                          .borderRadius(10)
                          .backgroundColor("#FFF8F5")
                          .padding(10)
                          .width(120)
                          .height(50)
                          .margin({
                            right:10
                          })
                          Column(){
                            Text("消费者权益保护")
                              .fontSize(11)
                              .margin({
                                bottom:5
                              })
                            Text("学习守护权益")
                              .fontColor("#837E7A")
                              .fontSize(11)
                              .margin({
                                left:-10
                              })
                          }
                          .borderRadius(10)
                          .backgroundColor("#FFF8F5")
                          .padding(10)
                          .width(120)
                          .height(50)
                        }
                        .margin({
                          top:10
                        })
                      }
                      .padding(12)
                      .borderRadius(6)
                      .backgroundColor(Color.White)
                      .margin({
                        bottom:10
                      })

                      Column(){
                        Text("线索")
                          .fontSize(15)
                          .margin({
                            left:-290
                          })
                        Row(){
                          Text("·")
                            .fontColor("#E7E7E7")
                            .fontSize(40)
                          Text("2025年放假安排出15炉！多了两天加厚调休怎么排？权威解答来了")
                            .textOverflow({overflow:TextOverflow.Ellipsis})
                            .maxLines(1)
                            .fontSize(13)
                            .fontColor("#585858")
                        }
                        .margin({
                          left:-12
                        })
                        Row(){
                          Text("·")
                            .fontColor("#E7E7E7")
                            .fontSize(40)
                            .margin({
                              left:-147
                            })
                          Text("如果你想买保险，一定要趁早")
                            .textOverflow({overflow:TextOverflow.Ellipsis})
                            .maxLines(1)
                            .fontSize(13)
                            .fontColor("#585858")
                        }
                        Row(){
                          Text("·")
                            .fontColor("#E7E7E7")
                            .fontSize(40)
                            .margin({
                              left:-157
                            })
                          Text("一起学ETF | ETF的投资策略")
                            .textOverflow({overflow:TextOverflow.Ellipsis})
                            .maxLines(1)
                            .fontSize(13)
                            .fontColor("#585858")
                        }
                        Row(){
                          Text("·")
                            .fontColor("#E7E7E7")
                            .fontSize(40)
                            .margin({
                              left:-159
                            })
                          Text("价值投资者的四大投资原则")
                            .textOverflow({overflow:TextOverflow.Ellipsis})
                            .maxLines(1)
                            .fontSize(13)
                            .fontColor("#585858")
                        }
                        Row(){
                          Text("·")
                            .fontColor("#E7E7E7")
                            .fontSize(40)
                            .margin({
                              left:-146
                            })
                          Text("银行平台购买黄金的隐藏秘密")
                            .textOverflow({overflow:TextOverflow.Ellipsis})
                            .maxLines(1)
                            .fontSize(13)
                            .fontColor("#585858")
                        }
                      }
                      .padding(12)
                      .borderRadius(6)
                      .backgroundColor("#fff")
                    }
                    .margin({
                      left:12,
                      right:12
                    })

                  }
                  .backgroundColor("#F8F8F8")
                  .height(1000)
                  .width("100%")
                  .borderRadius({
                    topLeft: 20,
                    topRight: 20

                  })
                }
                .height(2670)
                .width("100%")
                //为了让测试文本完整展示
                .padding({
                  bottom: 60
                })
              }
            }
            // .width('100%')
            // .height('100%')

            // 初期需要加上这个，要不看不到1的stack
            // .zIndex(2)

          }
          .height('100%')
          .width('100%')
          .zIndex(1)
          .backgroundColor("#F8F8F8")
        }
        // Text('首页内容')
      }
      .tabBar(this.myBuilder(0,'首页',$r('app.media.shouye'),$r('app.media.shouyejihuo')))
      TabContent(){
        Stack({
          alignContent: Alignment.Bottom
        }){
          Stack({ alignContent: Alignment.Top }){
            //头部
            Row(){
              Text("小招")
                .fontSize(10)
                .width(30)
                .height(15)
                .fontColor("#C5595B")
                .textAlign(TextAlign.Center)
                .fontWeight(FontWeight.Bold)
                .backgroundColor("#FFFDFA")
                .borderRadius(3)
              Text("依据资金用途，为你精准匹配理财产品  >")
                .fontColor(Color.White)
                .fontSize(11)
                .padding({
                  left:10,
                  right:90
                })
              Image($r("app.media.sousuo"))
                .width(15)
                .fillColor(Color.White)

            }
            .width("100%")
            .height(55)
            .backgroundColor("#FE5960")
            .zIndex(1)
            .padding({
              left:5,
              top:8,
              right:5
            })

            Scroll(){
              Column(){
                //闭眼
                Column(){
                  Stack(){
                    Row(){
                      Text(this.assetAmount)
                        .fontSize(14)
                        .fontWeight(FontWeight.Bold)
                        .padding({
                          right:5,
                          left:10
                        })
                      Image($r(`${this.eyeIcon}`))
                        .width(25)
                        .onClick(() => this.toggleAssetVisibility()); // 点击图标切换状态
                      Text(this.assetAmount)
                        .fontSize(14)
                        .fontWeight(FontWeight.Bold)
                        .padding({
                          left:160
                        })
                    }
                    .backgroundColor(Color.White)
                    .linearGradient({
                      // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
                      colors: [
                        [0xFFCAC9, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
                        [0xFDF5F3, 2.3],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
                      ]})
                    .width(330)
                    .height(50)
                    .borderRadius({
                      topLeft:10,
                      topRight:10
                    })
                  }
                  .width("100%")
                  .padding({
                    top:65
                  })
                  .backgroundColor("#FE5960")

                  Row(){
                    Text("总资产(元)")
                      .fontColor("#807879")
                      .fontSize(14)
                      .padding({
                        left:10,
                        right:175
                      })
                    Text("昨日收益>")
                      .fontColor("#807879")
                      .fontSize(14)
                  }
                  .padding({bottom:10})
                  .backgroundColor("#FDF5F3")
                  .width(330)
                  .height(35)
                  .borderRadius({
                    bottomRight:10,
                    bottomLeft:10
                  })
                }
                Column(){
                  Column({space:10}){
                    //第一行
                    Row() {
                      //一个链接 开始
                      Column() {
                        Image($r("app.media.licai"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("理财")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束

                      //一个链接 开始
                      Column() {
                        Image($r("app.media.jijin"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("基金")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束

                      //一个链接 开始
                      Column() {
                        Image($r("app.media.yusan"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("保险")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束
                      //一个链接 开始
                      Column() {
                        Image($r("app.media.cunkuan"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("存款")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束
                      //一个链接 开始
                      Column() {
                        Image($r("app.media.huangjin"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("黄金")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束
                    }
                    .margin({
                      top:10,
                      bottom:10
                    })
                    // 第二行
                    Row() {
                      //一个链接 开始
                      Column() {
                        Image($r("app.media.kuajing"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("跨境金融")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束

                      //一个链接 开始
                      Column(){
                        Image($r("app.media.kuaishu"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("快赎专区")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)
                      //一个链接 结束

                      //一个链接 开始
                      Column() {
                        Image($r("app.media.zhaozhaobao"))
                          .width(30)
                          .margin({
                            bottom: 8
                          })
                        Text("朝朝宝")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束
                      //一个链接 开始
                      Column() {
                        Image($r("app.media.tree"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("TREE配置")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束
                      //一个链接 开始
                      Column() {
                        Image($r("app.media.gengduo"))
                          .width(28)
                          .margin({
                            bottom: 8
                          })
                        Text("全部")
                          .fontSize(12)
                          .fontColor("#666")
                      }
                      .layoutWeight(1)

                      //一个链接 结束

                    }

                    Tabs({barPosition:BarPosition.Start}){
                      TabContent(){
                        Column(){
                          Row(){
                            Text("闲钱")
                              .fontSize(14)
                            Text("随到随投")
                              .fontSize(14)
                              .fontColor("#E40907")
                            Text(",   期满随时可赎")
                              .fontSize(14)
                          }
                          .padding({bottom:10})
                          .margin({bottom:10})
                          Row(){

                            Text("买入")
                              .fontSize(12)
                              .fontColor("#848484")
                              .width(30)
                              .height(15)
                              .backgroundColor("#F0F0F0")
                              .borderRadius(3)
                              .textAlign(TextAlign.Center)
                              .margin({
                                left:-80,
                                right:100
                              })

                            Text("持有期满")
                              .fontSize(12)
                              .fontColor("#C75D1A")
                              .width(60)
                              .height(15)
                              .borderRadius(3)
                              .backgroundColor("#FEF7E3")
                              .textAlign(TextAlign.Center)

                          }
                          .padding({top:15})
                          Row(){
                            Column(){
                              Text("封闭7天/30天")
                                .fontColor("#848484")
                                .fontSize(12)
                                .width(150)
                                .height(25)
                                .backgroundColor("#F0F0F0")
                                .textAlign(TextAlign.Center)
                                .borderRadius(15)
                            }
                            .margin({
                              left:-120,
                              bottom:20
                            })
                            Text("每日可赎，一般T+1到账")
                              .fontColor("#FFFFFF")
                              .fontSize(12)
                              .width(150)
                              .height(25)
                              .backgroundColor("#EA616B")
                              .textAlign(TextAlign.Center)
                              .borderRadius(15)
                              .position({x:10})
                          }
                          .padding({
                            top:10,
                            bottom:10
                          })

                          Row(){
                            Column(){
                              Text("7天闲钱理财")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5
                                })
                              Text("2.68%")
                                .fontColor("#E40907")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5
                                })
                              Text("成立以来年化")
                                .fontColor("#848484")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5
                                })
                            }
                            .padding({right:50})
                            Column(){
                              Text("30天闲钱理财")
                                .fontSize(14)
                                .padding({
                                  top:10,
                                  bottom:5
                                })
                              Text("2.69%")
                                .fontColor("#E40907")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5
                                })
                              Text("成立以来年化")
                                .fontColor("#848484")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5
                                })
                            }
                          }
                        }
                      }
                      .tabBar("闲钱理财")
                      TabContent(){
                        Column(){
                          Row(){
                            Text("随时要用")
                              .fontSize(17)
                              .fontColor("#E40907")
                            Text("的钱放这里")
                              .fontSize(17)
                          }
                          .padding({
                            bottom:15
                          })
                          .margin({bottom:15})
                          Text("赎回实时到账")
                            .fontSize(14)
                            .fontColor("#848484")
                            .padding({bottom:30})
                          Row(){
                            Column(){
                              Text("R1低风险")
                                .fontColor("#E40907")
                                .fontSize(15)
                              Text("80支产品")
                                .fontSize(13)
                                .fontColor("#848484")
                                .padding({top:10})
                            }
                            .padding({
                              right:30
                            })
                            Column(){
                              Text("实时到账")
                                .fontColor("#E40907")
                                .fontSize(15)
                              Text("每天每支1万")
                                .fontSize(13)
                                .fontColor("#848484")
                                .padding({top:10})
                            }
                            .padding({
                              right:30
                            })
                            Column(){
                              Text("每年正收益")
                                .fontColor("#E40907")
                                .fontSize(15)
                              Text("历史无亏损")
                                .fontSize(13)
                                .fontColor("#848484")
                                .padding({top:10})
                            }

                          }
                          Text("去购买")
                            .fontSize(15)
                            .width(100)
                            .height(30)
                            .borderRadius(20)
                            .textAlign(TextAlign.Center)
                            .backgroundColor("#FE5960")
                            .margin({top:30})
                            .fontColor("#FFFFFFFF")
                        }
                      }
                      .tabBar("朝朝宝2号")
                      TabContent(){
                        Column(){
                          Row(){
                            Column(){
                              Row(){
                                Text("周周宝")
                                  .fontSize(14)
                                  .padding({
                                    bottom:5
                                  })
                                  .margin({right:5})
                                Text("稳健低波")
                                  .fontSize(12)
                                  .fontColor("#C2713E")
                                  .width(60)
                                  .height(15)
                                  .borderRadius(3)
                                  .backgroundColor("#FAF2E6")
                                  .textAlign(TextAlign.Center)
                              }

                              Text("3.27%")
                                .fontColor("#E40907")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5,
                                  right:65
                                })
                              Text("成立以来年化")
                                .fontColor("#848484")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5,
                                  right:25
                                })
                            }
                            .padding({right:40})
                            .margin({left:-50})
                            Column(){
                              Text("月月宝")
                                .fontSize(14)
                                .padding({
                                  bottom:5,
                                  right:40
                                })
                              Text("2.83%")
                                .fontColor("#E40907")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5,
                                  right:40
                                })
                              Text("成立以来年化")
                                .fontColor("#848484")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5
                                })
                            }
                          }
                          .padding({bottom:10})
                          Row(){
                            Column(){
                              Text("季季宝")
                                .fontSize(14)
                                .padding({
                                  top:7,
                                  bottom:5,
                                  right:40
                                })
                              Text("2.91%")
                                .fontColor("#E40907")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5,
                                  right:40
                                })
                              Text("成立以来年化")
                                .fontColor("#848484")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5
                                })
                            }
                            .padding({right:60})
                            .margin({left:-50})
                            Column(){
                              Text("半年宝")
                                .fontSize(14)
                                .padding({
                                  top:7,
                                  bottom:5,
                                  right:40
                                })
                              Text("2.63%")
                                .fontColor("#E40907")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5,
                                  right:40
                                })
                              Text("成立以来年化")
                                .fontColor("#848484")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5
                                })
                            }
                          }
                          .padding({bottom:10})
                          Row(){
                            Column(){
                              Row(){
                                Text("多月宝")
                                  .fontSize(14)
                                  .padding({
                                    top:7,
                                    bottom:5
                                  })
                                Text("6-12个月")
                                  .fontSize(12)
                                  .fontColor("#C2713E")
                                  .width(60)
                                  .height(15)
                                  .borderRadius(3)
                                  .backgroundColor("#FAF2E6")
                                  .textAlign(TextAlign.Center)
                              }

                              Text("2.60%-3.60%")
                                .fontColor("#E40907")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5,
                                  right:13
                                })
                              Text("业绩比较基准")
                                .fontColor("#848484")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5,
                                  right:13
                                })
                            }
                            .padding({right:40})
                            .margin({left:-30})
                            Column(){
                              Row(){
                                Text("定期宝")
                                  .fontSize(14)
                                  .padding({
                                    top:7,
                                    bottom:5
                                  })
                                Text("长钱优选")
                                  .fontSize(12)
                                  .fontColor("#C2713E")
                                  .width(60)
                                  .height(15)
                                  .borderRadius(3)
                                  .backgroundColor("#FAF2E6")
                                  .textAlign(TextAlign.Center)
                              }

                              Text("2.50%-4.30%")
                                .fontColor("#E40907")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5,
                                  right:13
                                })
                              Text("业绩比较基准")
                                .fontColor("#848484")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5,
                                  right:13
                                })
                            }
                          }
                          Text("")
                        }
                      }
                      .tabBar("多宝理财")
                      TabContent(){
                        Column(){
                          Row(){
                            Image($r("app.media.maisui"))
                              .width(40)
                            Column(){
                              Text("稳健投资新选择")
                                .fontSize(17)
                                .fontColor("#814613")
                              Text("多享基金")
                                .fontColor("#9C8845")
                                .fontSize(15)
                                .padding({top:6})
                            }
                            Image($r("app.media.maisuiR"))
                              .width(40)
                          }
                          .padding({
                            bottom:20
                          })
                          Flex({
                            direction:FlexDirection.Row,
                            justifyContent:FlexAlign.SpaceAround
                          }){
                            Column(){
                              Text("周周享")
                                .fontSize(14)
                                .padding({
                                  bottom:5,
                                  right:55
                                })
                              Text("天虹中证同业存单AAA指数7天持有")
                                .fontSize(13)
                                .fontColor("#848484")
                                .textOverflow({overflow:TextOverflow.Ellipsis})
                                .maxLines(1)

                              Text("2.45%")
                                .fontColor("#E40907")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5,
                                  right:55
                                })
                              Text("成立以来年化")
                                .fontColor("#848484")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5,
                                  right:15
                                })
                            }
                            .width(110)
                            Column(){
                              Text("月月享")
                                .fontSize(14)
                                .padding({
                                  bottom:5,
                                  right:40
                                })
                              Text("傅时安悦短债C")
                                .fontSize(13)
                                .fontColor("#848484")
                                .textOverflow({overflow:TextOverflow.Ellipsis})
                                .maxLines(1)
                              Text("3.23%")
                                .fontColor("#E40907")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5,
                                  right:40
                                })
                              Text("成立以来年化")
                                .fontColor("#848484")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5
                                })
                            }
                            .width(110)

                            Column(){
                              Text("季季享")
                                .fontSize(14)
                                .padding({
                                  bottom:5,
                                  right:55
                                })
                              Text("招商稳乐中短债90天持有期A")
                                .fontSize(13)
                                .fontColor("#848484")
                                .textOverflow({overflow:TextOverflow.Ellipsis})
                                .maxLines(1)
                              Text("4.14%")
                                .fontColor("#E40907")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5,
                                  right:55
                                })
                              Text("成立以来年化")
                                .fontColor("#848484")
                                .fontSize(14)
                                .padding({
                                  top:5,
                                  bottom:5
                                })
                            }
                            .width(110)
                          }
                          .padding({left:10,
                            right:10,
                            top:40})
                        }
                      }
                      .tabBar("稳健优先")
                    }
                    .margin({
                      top:10
                    })
                    .width("90%")
                    .height(330)
                    .backgroundColor("#FFFFFF")
                    .borderRadius(10)
                    .linearGradient({
                      // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
                      colors: [
                        [0xFBE8C8, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
                        [0xFFFFFF, 0.3],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
                      ]})
                  }
                }
                Row(){
                  Text("TREE配置")
                    .fontSize(25)
                    .fontWeight(FontWeight.Bold)
                    .margin({
                      right:95
                    })
                  Text("查看我的配置情况")
                    .fontColor("#BCBCBC")
                }
                .margin({top:20})
                // 活钱管理
                Column(){
                  Row(){
                    Text("活钱管理")
                      .fontWeight(80)
                      .fontSize(18)
                      .margin({
                        right:10,
                        left:10
                      })
                    Text("主投银行存款等货币市场工具")
                      .padding({right:20})
                      .fontSize(14)
                      .fontColor("#BCBCBC")
                    Text("更多")
                      .fontColor("#888888")
                  }
                  .margin({top:10})
                  Column(){
                    Row(){
                      Row(){
                        Text("易淘金21号")
                        Text("代销")
                          .fontSize(12)
                          .border({
                            color:"#A19694",
                            width:1
                          })
                          .fontColor("#A19694")
                      }
                      .margin({
                        left:10,
                        right:70
                      })
                      Text("7日年化")
                        .fontColor("#888888")
                      Text("2.45%")
                        .fontColor("#E0454A")
                        .fontSize(18)

                    }
                    .padding({
                      top:10,
                      bottom:30
                    })
                    Text(){
                      Span("长盈理财 ")
                        .fontColor("#E0454A")
                      Span("| 近1月每日收益")
                      Span("前20%")
                        .fontColor("#E0454A")
                    }
                    .fontSize(18)
                    Row(){
                      Text("历史天天正收益 活钱百里挑一")
                        .fontColor("#888888")
                        .margin({
                          left:40
                        })
                      Image($r("app.media.beijingfudai"))
                        .width(50)
                        .margin({
                          left:0
                        })
                    }
                  }
                  .padding({
                    bottom:30
                  })
                  .margin({
                    top:20,
                    left:20,
                    right:20
                  })
                  .borderRadius(6)
                  .width("90%")
                  .backgroundColor("#FEFDFB")

                  Flex({direction:FlexDirection.Row}){
                    Column(){
                      Text("直接用")
                        .textAlign(TextAlign.Center)
                        .fontColor("#EF9A50")
                        .fontSize(12)
                        .backgroundColor("#FFF3E5")
                        .padding({
                          top:2,
                          bottom:2,
                          left:15,
                          right:15
                        })
                        .margin({
                          top:3,
                          left:2
                        })
                        .borderRadius(6)
                      Text("可支付/转账")
                        .fontSize(12)
                        .padding({
                          top:5,
                          bottom:5
                        })
                      Text("朝朝宝")
                        .padding({
                          bottom:8
                        })
                        .fontColor("#A19694")
                        .fontSize(11)
                      Text("1.57%")
                        .padding({
                          bottom:5
                        })
                        .fontColor("#CF555A")
                      Text("平均7日年化")
                        .fontColor("#A19694")
                        .padding({
                          left:10,
                          bottom:14
                        })
                        .fontSize(10)
                    }
                    .borderRadius(6)
                    .layoutWeight(1)
                    .backgroundColor("#fff")
                    .margin({
                      right:10,
                      left:5
                    })

                    Column(){
                      Text("实时到")
                        .textAlign(TextAlign.Center)
                        .fontColor("#EF9A50")
                        .fontSize(12)
                        .backgroundColor("#FFF3E5")
                        .padding({
                          top:2,
                          bottom:2,
                          left:15,
                          right:15
                        })
                        .margin({
                          top:3,
                          left:2
                        })
                        .borderRadius(6)
                      Text("100+支产品")
                        .fontSize(12)
                        .padding({
                          top:5,
                          bottom:5
                        })
                      Text("快赎专区")
                        .padding({
                          bottom:8
                        })
                        .fontColor("#A19694")
                        .fontSize(11)
                      Text("3.01%")
                        .padding({
                          bottom:6
                        })
                        .fontColor("#CF555A")
                      Text("最高7日年化")
                        .fontColor("#A19694")
                        .padding({
                          left:10,
                          bottom:4
                        })
                        .fontSize(10)
                    }
                    .borderRadius(6)
                    .padding({
                      bottom:10
                    })
                    .layoutWeight(1)
                    .backgroundColor("#fff")
                    .margin({
                      right:10,
                      left:5
                    })

                    Column(){
                      Text("T+1到账")
                        .textAlign(TextAlign.Center)
                        .fontColor("#EF9A50")
                        .fontSize(12)
                        .backgroundColor("#FFF3E5")
                        .padding({
                          top:2,
                          bottom:2,
                          left:10,
                          right:12
                        })
                        .margin({
                          top:3,
                          left:2
                        })
                        .borderRadius(6)
                      Text("随时申赎")
                        .fontSize(12)
                        .padding({
                          top:5,
                          bottom:5
                        })
                      Row(){
                        Text("兴银天银行想知道哪些产品适合自己？选小招就对啦")
                          // .padding({
                          //   bottom:8
                          // })
                          .textOverflow({overflow:TextOverflow.Ellipsis})
                          .maxLines(1)
                          .fontSize(11)
                          .lineHeight(14)
                          .fontColor("#A19694")
                        Text("代销")
                          .fontSize(9)
                          .border({
                            color:"#A19694",
                            width:1
                          })
                          .fontColor("#A19694")
                      }
                      .padding({
                        left:10,
                        right:30,
                        bottom:8
                      })
                      Text("3.35%")
                        .padding({
                          bottom:5
                        })
                        .fontColor("#CF555A")
                      Text("7日年化")
                        .fontColor("#A19694")
                        .padding({
                          left:5,
                          bottom:5
                        })
                        .fontSize(10)
                    }
                    .borderRadius(6)
                    .padding({
                      bottom:10
                    })
                    .layoutWeight(1)
                    .backgroundColor("#fff")
                    .margin({
                      right:10,
                      left:5
                    })
                  }
                  .margin({
                    top:10,
                    left:12,
                    right:12
                  })
                  .borderRadius(6)


                }
                .height(360)
                .borderRadius(6)
                .backgroundColor("#F2F6FF")
                .margin({
                  top:10,
                  left:12,
                  right:12
                })
                .width("90%")

                // 稳健投资
                Column(){
                  Row(){
                    Text("稳健投资")
                      .fontWeight(80)
                      .fontSize(20)
                      .margin({
                        right:10,
                        left:10
                      })
                    Text("债市回暖 现在或是买入好时机")
                      .padding({right:20})
                      .fontSize(14)
                      .fontColor("#BCBCBC")
                    Text("更多")
                      .fontColor("#888888")
                  }
                  .margin({top:10})
                  Column(){
                    Row(){
                      Text("招商稳乐中短债90天持有期A")
                        .textOverflow({overflow:TextOverflow.Ellipsis})
                        .maxLines(1)
                        .fontSize(14)
                        .lineHeight(14)
                        .margin({
                          left:10,
                          right:10
                        })
                      Row(){
                        Text("近一年涨跌幅")
                          .fontColor("#888888")
                          .fontSize(14)
                        Text("4.13%")
                          .fontColor("#E0454A")
                          .fontSize(18)
                      }
                    }
                    .padding({
                      top:10,
                      bottom:25,
                      right:150
                    })
                    Column(){
                      Text(){
                        Span("成立")
                          .fontColor("#5A5A5A")
                        Span("14")
                          .fontColor("#E0454A")
                        Span("个季度均为正收益")
                          .fontColor("#5A5A5A")
                      }
                      .fontSize(12)
                      .padding({
                        bottom:8
                      })
                      Image($r("app.media.zhuxingtu"))
                        .width("100%")
                      Row(){
                        Text("2022年1年度")
                          .fontColor("#BCBCBC")
                          .layoutWeight(1)
                          .fontSize(10)
                        Text("2024年4季度")
                          .fontColor("#BCBCBC")
                          .fontSize(10)
                      }
                      .padding({top:6})
                    }

                  }
                  .padding({
                    bottom:10
                  })
                  .margin({
                    top:20,
                    left:20,
                    right:20
                  })
                  .borderRadius(6)
                  .width("90%")
                  .backgroundColor("#F7F7F7")

                  Flex({direction:FlexDirection.Row}){
                    Column(){
                      Text("稳健低波")
                        .textAlign(TextAlign.Center)
                        .fontColor("#EF9A50")
                        .fontSize(12)
                        .backgroundColor("#FFF3E5")
                        .padding({
                          top:2,
                          bottom:2,
                          left:15,
                          right:15
                        })
                        .margin({
                          top:3,
                          left:2
                        })
                        .borderRadius(6)
                      Text("R1低风险")
                        .fontSize(12)
                        .padding({
                          top:5,
                          bottom:5
                        })
                      Row(){
                        Text("招银理财丰润（安心）高评级封闭26号A")
                          .textOverflow({overflow:TextOverflow.Ellipsis})
                          .maxLines(1)
                          .fontSize(11)
                          .lineHeight(14)
                          .fontColor("#A19694")
                        Text("代销")
                          .fontSize(9)
                          .border({
                            color:"#A19694",
                            width:1
                          })
                          .fontColor("#A19694")
                      }
                      .padding({
                        left:10,
                        right:30,
                        bottom:8
                      })
                      Text("2.00%-2.50%")
                        .padding({
                          bottom:5
                        })
                        .fontSize(10)
                        .fontColor("#866350")
                      Text("业绩比较基准")
                        .fontColor("#A19694")
                        .padding({
                          left:10,
                          bottom:14
                        })
                        .fontSize(10)
                    }
                    .borderRadius(6)
                    .layoutWeight(1)
                    .backgroundColor("#fff")
                    .margin({
                      right:10,
                      left:5
                    })

                    Column(){
                      Text("固收增强")
                        .textAlign(TextAlign.Center)
                        .fontColor("#EF9A50")
                        .fontSize(12)
                        .backgroundColor("#FFF3E5")
                        .padding({
                          top:2,
                          bottom:2,
                          left:15,
                          right:15
                        })
                        .margin({
                          top:3,
                          left:2
                        })
                        .borderRadius(6)
                      Text("长线优选")
                        .fontSize(12)
                        .padding({
                          top:5,
                          bottom:5
                        })
                      Row(){
                        Text("增盈日开370天持有1号A667451A")
                          .textOverflow({overflow:TextOverflow.Ellipsis})
                          .maxLines(1)
                          .fontSize(11)
                          .lineHeight(14)
                          .fontColor("#A19694")
                        Text("代销")
                          .fontSize(9)
                          .border({
                            color:"#A19694",
                            width:1
                          })
                          .fontColor("#A19694")
                      }
                      .padding({
                        left:10,
                        right:30,
                        bottom:8
                      })
                      Text("2.00%-3.50%")
                        .padding({
                          bottom:6
                        })
                        .fontSize(10)
                        .fontColor("#866350")
                      Text("业绩比较基准")
                        .fontColor("#A19694")
                        .padding({
                          left:10,
                          bottom:4
                        })
                        .fontSize(10)
                    }
                    .borderRadius(6)
                    .padding({
                      bottom:10
                    })
                    .layoutWeight(1)
                    .backgroundColor("#fff")
                    .margin({
                      right:10,
                      left:5
                    })

                    Column(){
                      Text("稳中求进")
                        .textAlign(TextAlign.Center)
                        .fontColor("#EF9A50")
                        .fontSize(12)
                        .backgroundColor("#FFF3E5")
                        .padding({
                          top:2,
                          bottom:2,
                          left:10,
                          right:12
                        })
                        .margin({
                          top:3,
                          left:2
                        })
                        .borderRadius(6)
                      Text("固本增利")
                        .fontSize(12)
                        .padding({
                          top:5,
                          bottom:5
                        })
                      Row(){
                        Text("鹏华稳健添利债券C")
                          .textOverflow({overflow:TextOverflow.Ellipsis})
                          .maxLines(1)
                          .fontSize(11)
                          .lineHeight(14)
                          .fontColor("#A19694")
                      }
                      .padding({
                        left:10,
                        right:10,
                        bottom:8
                      })
                      Text("4.74%")
                        .padding({
                          bottom:5
                        })
                        .fontColor("#866350")
                      Text("近一年涨跌幅")
                        .fontColor("#A19694")
                        .padding({
                          left:5,
                          bottom:5
                        })
                        .fontSize(10)
                    }
                    .borderRadius(6)
                    // .padding({
                    //   bottom:10
                    // })
                    .layoutWeight(1)
                    .backgroundColor("#fff")
                    .margin({
                      right:10,
                      left:5
                    })
                  }
                  .margin({
                    top:10,
                    left:12,
                    right:12
                  })
                  .borderRadius(6)

                  Text("业绩基准不代表未来表现和实际收益。丰润安心高评级26：业绩比较基准\n" +
                    "不是预期收益率，不代表产品的未来表现和实际收益，不构成对产品" +
                    "收益的承诺。产品不低于80%的资金投资于存款、债券等固定收益类" +
                    "资产，业绩比较基准参考中债新综合指数，考虑期限收益、资本利得" +
                    "收益、产品费用等因素，并结合产品投资策略进行测算，确定本理财" +
                    "产品业绩比较基准。\n" +
                    "增盈370天1号：业绩比较基准不代表产品的未来表现和实际收益。以" +
                    "产品投资不低于80%固定收益类资产、合计0%-20%权益类资产和商" +
                    "品及金融衍生品类资产为例，考虑期限收益、资本利得收益、产品费用等因素，并结合产品" +
                    "投资策略进行测算，得出本理财产品业绩比较基准。")
                    .textOverflow({overflow:TextOverflow.Ellipsis})
                    .maxLines(1)
                    .fontSize(11)
                    .lineHeight(14)
                    .fontColor("#BCBCBC")
                    .padding({
                      top:5
                    })
                    .width("90%")
                    .onClick(()=>{
                      this.dialogControllerConfirm.open()
                    })

                }
                .height(360)
                .borderRadius(6)
                .backgroundColor("#FFFAF4")
                .margin({
                  top:20,
                  left:12,
                  right:12
                })
                .width("90%")

                //进取投资
                Column(){
                  Row(){
                    Text("进取投资")
                      .fontSize(18)
                    Text("主投股票等中高弹性资产")
                      .fontSize(13)
                      .fontColor("#929292")
                      .padding({left:5})
                    Text("更多")
                      .fontSize(13)
                      .fontColor("#929292")
                      .padding({left:50})
                  }
                  .margin({left:-10})
                  .padding({top:15})
                  Tabs({barPosition:BarPosition.Start}){
                    TabContent(){
                      Column(){
                        Row(){
                          Text("把握全球机会，分散投资风险")
                            .fontSize(14)
                            .fontColor("#939393")
                            .padding({right:70})
                          Text("更多 >")
                            .fontSize(14)
                            .fontColor("#939393")

                        }
                        .margin({top:30})
                        .width(310)
                        .height(30)
                        .backgroundColor("#F8F8F8")
                        .padding({left:10})
                        .borderRadius(5)

                        Row(){
                          Image($r("app.media.meigudapan"))
                            .width(60)
                            .margin({
                              left:-70
                            })
                          Column(){
                            Text("一键打包500家美股龙头")
                              .fontSize(15)
                              .padding({bottom:10})
                            Row(){
                              Text("25.94%")
                                .fontSize(15)
                                .fontColor("#E40907")
                                .padding({right:30})
                              Text("天弘标普500A")
                                .fontSize(13)
                                .fontColor("#575757")
                            }
                            .padding({bottom:10})
                            Text("近1年涨跌幅")
                              .fontColor("#909090")
                              .fontSize(12)
                              .padding({right:90})
                          }
                          .padding({left:20})
                        }
                        .padding({top:30})
                        // .backgroundColor("#f7f7f7")
                        // .height(100)
                        Row(){
                          Image($r("app.media.haiwaiguzhai"))
                            .width(60)
                            .margin({
                              left:-20
                            })
                          Column(){
                            Text("聚焦海外龙头，股债搭配抗波动")
                              .fontSize(15)
                              .padding({bottom:10})
                            Row(){
                              Text("13.31%")
                                .fontSize(15)
                                .fontColor("#E40907")
                                .padding({right:30})
                              Text("华夏海外聚享采用高性价比的全球配置&固收+策略，双优势加持，严控风险的同时积极主动地跨境投资。")
                                .fontSize(13)
                                .fontColor("#575757")
                                .textOverflow({overflow:TextOverflow.Ellipsis})
                                .maxLines(1)
                                .width(130)
                            }
                            .padding({bottom:10})
                            Text("近1年涨跌幅")
                              .fontColor("#909090")
                              .fontSize(12)
                              .padding({right:140})
                          }
                          .padding({left:20})
                        }
                        .padding({top:20})
                        Row(){
                          Image($r("app.media.ganggukeji"))
                            .width(60)
                            .margin({
                              left:-45
                            })
                          Column(){
                            Text("一键布局港股科技龙头")
                              .fontSize(15)
                              .padding({bottom:10,right:30})
                            Row(){
                              Text("6.49%")
                                .fontSize(15)
                                .fontColor("#E40907")
                                .padding({right:30})
                              Text("天弘恒生科技指数A")
                                .fontSize(13)
                                .fontColor("#575757")
                            }
                            .padding({bottom:10})
                            Text("近1年涨跌幅")
                              .fontColor("#909090")
                              .fontSize(12)
                              .padding({right:115})
                          }
                          .padding({left:20})
                        }
                        .padding({top:20})


                      }
                      .margin({top:-70})
                    }
                    .tabBar("全球配置")
                    TabContent(){
                      Column(){
                        Text("行业分布平衡，适合长期投资")
                          .fontSize(14)
                          .fontColor("#939393")
                          .padding({right:70,left:10})
                          .width(310)
                          .height(30)
                          .borderRadius(5)
                          .backgroundColor("#F8F8F8")
                          .margin({top:30})

                        Row(){
                          Image($r("app.media.quxian1"))
                            .width(60)
                          Column(){
                            Text("旗舰宽基指数，”长期投资基本款")
                              .fontSize(15)
                              .padding({bottom:10})
                            Row(){
                              Text("13.08%")
                                .fontSize(15)
                                .fontColor("#E40907")
                                .padding({right:50})
                              Text("易方达沪深300ETF联结C")
                                .textOverflow({overflow:TextOverflow.Ellipsis})
                                .maxLines(1)
                                .width(120)
                                .fontSize(13)
                                .fontColor("#575757")
                            }
                            .padding({bottom:10})
                            Text("近1年涨跌幅")
                              .fontColor("#909090")
                              .fontSize(12)
                              .padding({right:145})
                          }
                          .padding({left:20})
                        }
                        .padding({top:30})
                        Row(){
                          Image($r("app.media.quxian2"))
                            .width(60)
                            .margin({
                              left:-30
                            })
                          Column(){
                            Text("历史连续9年正收益")
                              .fontSize(15)
                              .padding({bottom:10,right:60})
                            Row(){
                              Text("21.80%")
                                .fontSize(15)
                                .fontColor("#E40907")
                                .padding({right:50})
                              Text("天弘通利混合A")
                                .fontSize(13)
                                .fontColor("#575757")
                            }
                            .padding({bottom:10,})
                            Text("近1年涨跌幅")
                              .fontColor("#909090")
                              .fontSize(12)
                              .padding({right:120})
                          }
                          .padding({left:20})
                        }
                        .padding({top:20})
                        Row() {
                          Image($r("app.media.quxian3"))
                            .width(60)
                            .margin({
                              left: 15
                            })
                          Column() {
                            Text("红利+科技，捕捉长期价值")
                              .fontSize(15)
                              .padding({ bottom: 10, right: 45 })
                            Row() {
                              Text("22.53%")
                                .fontSize(15)
                                .fontColor("#E40907")
                                .padding({ right: 50, left: 20 })
                              Text("招耨辽商研究优选股票A")
                                .fontSize(13)
                                .fontColor("#575757")
                            }
                            .padding({ bottom: 10 })

                            Text("近1年涨跌幅")
                              .fontColor("#909090")
                              .fontSize(12)
                              .padding({ right: 150 })
                          }
                          .padding({ top: 20 })

                        }
                      }
                      .margin({top:-70})
                    }
                    .tabBar("均衡优选")
                    TabContent(){
                      Column(){
                        Text("高股息低波动，抗震求盈优选")
                          .borderRadius(5)
                          .fontSize(14)
                          .fontColor("#939393")
                          .padding({right:70,left:10})
                          .width(310)
                          .height(30)
                          .backgroundColor("#F8F8F8")
                          .margin({top:30})

                        Row(){
                          Image($r("app.media.quxian4"))
                            .width(60)
                          Column(){
                            Text("持有体验佳，长期投资利器")
                              .fontSize(15)
                              .padding({bottom:10,right:35})
                            Row(){
                              Text("15.95%")
                                .fontSize(15)
                                .fontColor("#E40907")
                                .padding({right:50})
                              Text("创金合信中证红利低波动指数C")
                                .textOverflow({overflow:TextOverflow.Ellipsis})
                                .maxLines(1)
                                .width(120)
                                .fontSize(13)
                                .fontColor("#575757")
                            }
                            .padding({bottom:10})
                            Text("近1年涨跌幅")
                              .fontColor("#909090")
                              .fontSize(12)
                              .padding({right:150})
                          }
                          .padding({left:20})
                        }
                        .padding({top:30})
                        Row(){
                          Image($r("app.media.quxian5"))
                            .width(60)
                            .margin({
                              left:12
                            })
                          Column(){
                            Text("聚焦高股息，追求长期回报")
                              .fontSize(15)
                              .padding({bottom:10,right:60})
                            Row(){
                              Text("26.03%")
                                .fontSize(15)
                                .fontColor("#E40907")
                                .padding({right:50})
                              Text("永赢股息优选C")
                                .fontSize(13)
                                .fontColor("#575757")
                                .padding({right:50})
                            }
                            .padding({bottom:10,})
                            Text("近1年涨跌幅")
                              .fontColor("#909090")
                              .fontSize(12)
                              .padding({right:167})
                          }
                          .padding({left:20})
                        }
                        .padding({top:20})
                        Row() {
                          Image($r("app.media.quxian6"))
                            .width(60)
                            .margin({left:12})

                          Column() {
                            Text("港股+红利”, 捕捉长期价值")
                              .fontSize(15)
                              .padding({ bottom: 10, right: 55 })
                            Row() {
                              Text("24.30%")
                                .fontSize(15)
                                .fontColor("#E40907")
                                .padding({ right: 45, left: 32 })
                              Text("工银瑞信红利优享灵活配置A")
                                .fontSize(13)
                                .textOverflow({overflow:TextOverflow.Ellipsis})
                                .maxLines(1)
                                .width(120)
                                .fontColor("#575757")
                                .padding({})
                            }
                            .padding({ bottom: 10,right:45 })

                            Text("近1年涨跌幅")
                              .fontColor("#909090")
                              .fontSize(12)
                              .padding({ right: 160 })
                          }
                          .padding({ top: 20 })
                          .margin({left:-8})

                        }
                      }
                      .margin({top:-70})
                    }
                    .tabBar("红利策略")
                    TabContent(){
                      Column(){
                        Row(){
                          Text("优选首发基金，震荡市更灵活")
                            .fontSize(14)
                            .fontColor("#939393")
                            .padding({right:70})
                          Text("更多 >")
                            .fontSize(14)
                            .fontColor("#939393")

                        }
                        .width(310)
                        .height(30)
                        .backgroundColor("#F8F8F8")
                        .padding({left:10})
                        .margin({top:50,bottom:10})
                        .borderRadius(5)
                        Row(){
                          Image($r("app.media.hongli"))
                            .width(60)
                          Column(){
                            Text("红利家族再添新成员!")
                              .fontSize(15)
                              .padding({bottom:10,right:75})
                            Text("创金合信红利甄选量化选股混合C")
                              .fontColor("#909090")
                              .fontSize(13)
                              .padding({
                                right:25
                              })
                            Row(){
                              Image($r("app.media.benpao"))
                                .width(12)
                              Text(){
                                Span("5 ")
                                  .fontColor("#E40907")
                                  .fontSize(12)
                                Span("天")
                                  .fontSize(12)
                                Span(" 23 ")
                                  .fontColor("#E40907")
                                  .fontSize(12)
                                Span("时")
                                  .fontSize(12)
                                Span(" 55 ")
                                  .fontColor("#E40907")
                                  .fontSize(12)
                                Span("分")
                                  .fontSize(12)
                                Span(" 11 ")
                                  .fontColor("#E40907")
                                  .fontSize(12)
                                Span("秒 后募集结束")
                                  .fontSize(12)
                              }
                              .padding({
                                left:8
                              })

                            }
                            .padding({
                              left:7
                            })
                            .backgroundColor("#F7F7F7")
                            .borderRadius(3)
                            .width(215)
                            .height(20)
                            .margin({top:10})


                          }
                          .padding({left:20})
                        }
                        .padding({top:30,bottom:5})
                        Row(){
                          Image($r("app.media.junheng"))
                            .width(60)
                            .margin({left:15})
                          Column(){
                            Text("均衡布局，掘金新质生产力")
                              .fontSize(15)
                              .padding({bottom:10,right:75})
                            Text("平安产业趋势混合C")
                              .fontColor("#909090")
                              .fontSize(13)
                              .margin({right:140})
                            Row(){
                              Image($r("app.media.benpao"))
                                .width(12)
                              Text(){
                                Span("5 ")
                                  .fontColor("#E40907")
                                  .fontSize(12)
                                Span("天")
                                  .fontSize(12)
                                Span(" 23 ")
                                  .fontColor("#E40907")
                                  .fontSize(12)
                                Span("时")
                                  .fontSize(12)
                                Span(" 55 ")
                                  .fontColor("#E40907")
                                  .fontSize(12)
                                Span("分")
                                  .fontSize(12)
                                Span(" 11 ")
                                  .fontColor("#E40907")
                                  .fontSize(12)
                                Span("秒 后募集结束")
                                  .fontSize(12)
                              }
                              .padding({
                                left:8
                              })

                            }
                            .padding({
                              left:7
                            })
                            .backgroundColor("#F7F7F7")
                            .borderRadius(3)
                            .width(215)
                            .height(20)
                            .margin({top:10,right:40})


                          }
                          .padding({left:20})
                        }
                        .padding({top:30})

                      }
                      .margin({top:-145})

                    }
                    .tabBar("首发基金")
                  }
                }
                .margin({
                  top:12
                })
                .width("90%")
                .height(410)
                .backgroundColor("#FFFFFF")
                .borderRadius(10)
                .linearGradient({
                  // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
                  colors: [
                    [0xFDF5F2, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
                    [0xFFFFFF, 0.3],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
                  ]})

                // 保障管理
                Column(){
                  Row(){
                    Text("保障管理")
                      .fontWeight(80)
                      .fontSize(20)
                      .margin({
                        right:10,
                        left:10
                      })
                    Text("提供人生保障为生活托底")
                      .padding({right:20})
                      .fontSize(14)
                      .fontColor("#BCBCBC")
                    Text("更多")
                      .fontColor("#888888")
                  }
                  .margin({top:10})
                  Flex({direction:FlexDirection.Column}){
                    Row(){
                      Image($r("app.media.baiwanyiliao"))
                        .margin({left:13})
                        .borderRadius(6)
                        .width(70)
                      Column(){
                        Row(){
                          Text("招惠保·百万医疗险")
                            .fontSize(14)
                            .margin({
                              top:5,
                              left:10
                            })
                          Text("全家投享优惠")
                            .textAlign(TextAlign.Center)
                            .fontColor("#F0601C")
                            .fontSize(12)
                            .backgroundColor("#FFF3E5")
                            .padding({
                              top:2,
                              bottom:2,
                              left:8,
                              right:8
                            })
                            .margin({
                              top:3,
                              left:2
                            })
                            .borderRadius(6)
                        }
                        Text("补充医保，住院医疗费0元起配")
                          .fontColor("#BCBCBC")
                          .fontSize(12)
                          .margin({
                            left:-30,
                            top:5,
                            bottom:10
                          })
                        Row(){
                          Text(){
                            Span("10.6")
                              .fontColor("#EF3736")
                              .fontSize(15)
                            Span("元起")
                              .fontSize(13)
                          }
                          .margin({
                            left:-35,
                            right:15
                          })
                          Text("最高600万报销金")
                            .fontSize(12)
                            .fontColor("#5699E2")
                        }
                      }
                    }
                    .layoutWeight(1)
                    Row(){
                      Image($r("app.media.duanqizhongji"))
                        .margin({left:13})
                        .borderRadius(6)
                        .width(70)
                      Column(){
                        Row(){
                          Text("全民福·短期重疾险")
                            .fontSize(14)
                            .margin({
                              top:5,
                              left:10
                            })
                          Text("保障全年")
                            .textAlign(TextAlign.Center)
                            .fontColor("#F0601C")
                            .fontSize(12)
                            .backgroundColor("#FFF3E5")
                            .padding({
                              top:2,
                              bottom:2,
                              left:8,
                              right:8
                            })
                            .margin({
                              top:3,
                              left:2
                            })
                            .borderRadius(6)
                        }
                        Text("生病有钱花，收入有保障")
                          .fontColor("#BCBCBC")
                          .fontSize(12)
                          .margin({
                            left:-37,
                            top:5,
                            bottom:10
                          })
                        Row(){
                          Text(){
                            Span("2.12")
                              .fontColor("#EF3736")
                              .fontSize(15)
                            Span("元起")
                              .fontSize(13)
                          }
                          .margin({
                            left:-5,
                            right:15
                          })
                          Text("70种疾病确诊即赔")
                            .fontSize(12)
                            .fontColor("#5699E2")
                        }
                      }
                    }
                    .layoutWeight(1)
                    Row(){
                      Image($r("app.media.changqichubei"))
                        .margin({left:13})
                        .borderRadius(6)
                        .width(70)
                      Column(){
                        Row(){
                          Text("小金袋·积蓄金")
                            .fontSize(14)
                            .margin({
                              top:5,
                              left:10
                            })
                          Text("收益确定")
                            .textAlign(TextAlign.Center)
                            .fontColor("#F0601C")
                            .fontSize(12)
                            .backgroundColor("#FFF3E5")
                            .padding({
                              top:2,
                              bottom:2,
                              left:8,
                              right:8
                            })
                            .margin({
                              top:3,
                              left:2
                            })
                            .borderRadius(6)
                        }
                        Text("可锁定2.63%+年均收益")
                          .fontColor("#BCBCBC")
                          .fontSize(12)
                          .margin({
                            left:-28,
                            top:5,
                            bottom:10
                          })
                        Row(){
                          Text(){
                            Span("100")
                              .fontColor("#EF3736")
                              .fontSize(15)
                            Span("元起")
                              .fontSize(13)
                          }
                          .margin({
                            left:-15,
                            right:15
                          })
                          Text("到期保证领取")
                            .fontSize(12)
                            .fontColor("#5699E2")
                        }
                      }
                    }
                    .layoutWeight(1)
                  }

                  .padding({
                    bottom:30
                  })
                  .margin({
                    top:20,
                    left:20,
                    right:20
                  })
                  .borderRadius(6)
                  .width("90%")
                  .backgroundColor("#FEFDFB")

                }
                .linearGradient({
                  // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
                  colors: [
                    [0xF1FDFD, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
                    [0xFFFFFF, 0.3],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
                  ]})
                .height(360)
                .borderRadius(6)
                // .backgroundColor("#F2F6FF")
                .margin({
                  top:10,
                  left:12,
                  right:12
                })



              }
            }

          }
          .height('100%')
          .width('100%')
          .zIndex(1)
          .backgroundColor("#F8F8F8")
        }
        // Text('财富内容')

      }
      .tabBar(this.myBuilder(1,'财富',$r('app.media.caifu1'),$r('app.media.caifu_jihua')))
      TabContent(){
        Stack({
          alignContent: Alignment.Bottom
        }) {
          //1，主体展示区域
          Stack({ alignContent: Alignment.Top }) {
            // 第一行轮播组件

            //1.搜索栏
            Row() {
              //左
              Image($r("app.media.dingwei"))
                .width(25)
                .fillColor("#fff")
              Text("保定")
                .padding({left:8})
                .fontColor("#fff")
              //中
              Row() {
                Image($r("app.media.sousuo"))
                  .width(20)
                  .fillColor("#fff")
                  .margin({
                    left: 10,
                    right: 5
                  })
                  .onClick(()=>{
                    router.pushUrl({
                      url:"pages/SousuoPage",
                    })
                  })
                // Text("星巴克笔笔立减2元起")
                //   .layoutWeight(1)
                //   .fontSize(12)
                //   .fontColor("#fff")
              }
              .height(32)
              .layoutWeight(1)
              // .backgroundColor('#FE5960')
              .border({
                color:"#fff1f0f0",
                width:1
              })
              .borderRadius(20)
              .margin({
                left: 25,
                right: 25
              })

              //右
              Column(){
                Image($r("app.media.dingdan"))
                  .width(25)
                  .fillColor("#fff")
                Text("订单")
                  .fontColor("#fff")
                  .fontSize(10)
              }

            }
            .width("100%")
            .height(60)
            // .backgroundColor("#FE5960")
            .zIndex(2)
            .padding({
              left: 10,
              right: 10,
              top:5
            })

            //1.1头部搜索结束

            Scroll() {
              Column() {
                Swiper(){
                  Image($r("app.media.th1"))
                    .borderRadius({ bottomLeft:10,bottomRight:10 })
                  Image($r("app.media.th2"))
                    .borderRadius({ bottomLeft:10,bottomRight:10 })
                  Image($r("app.media.th3"))
                    .borderRadius({ bottomLeft:10,bottomRight:10 })
                  Image($r("app.media.th4"))
                    .borderRadius({ bottomLeft:10,bottomRight:10 })
                  Image($r("app.media.th5"))
                    .borderRadius({ bottomLeft:10,bottomRight:10 })
                }
                .width("100%")
                .height(200)
                .padding({
                  top:12
                })
                .loop(true) // 开启循环
                .autoPlay(true) // 自动播放
                //定制小圆点
                .indicator(
                  Indicator.dot()
                    .itemWidth(8)
                    .itemHeight(8)
                      // .color(Color.White)
                    .selectedItemWidth(8)
                    .selectedItemHeight(8)
                    .selectedColor(Color.White)
                    .bottom(25)
                )

                // 导航栏
                Column(){
                  // 第一行
                  Row() {
                    //一个链接 开始
                    Column() {
                      Image($r("app.media.fanpiao"))
                        .width(28)
                        .margin({
                          bottom: 8
                        })
                      Text("饭票")
                        .fontSize(12)
                        .fontColor("#666")
                    }
                    .layoutWeight(1)

                    //一个链接 结束

                    //一个链接 开始
                    Column() {
                      Image($r("app.media.yuanquan"))
                        .width(28)
                        .margin({
                          bottom: 8
                        })
                      Text("影票")
                        .fontSize(12)
                        .fontColor("#666")
                    }
                    .layoutWeight(1)

                    //一个链接 结束

                    //一个链接 开始
                    Column() {
                      Image($r("app.media.chuxing"))
                        .width(28)
                        .margin({
                          bottom: 8
                        })
                      Text("出行")
                        .fontSize(12)
                        .fontColor("#666")
                    }
                    .layoutWeight(1)

                    //一个链接 结束
                    //一个链接 开始
                    Column() {
                      Image($r("app.media.bianminfuwu"))
                        .width(28)
                        .margin({
                          bottom: 8
                        })
                      Text("便民服务")
                        .fontSize(12)
                        .fontColor("#666")
                    }
                    .layoutWeight(1)

                    //一个链接 结束
                    //一个链接 开始
                    Column() {
                      Image($r("app.media.shenghuojiaofei"))
                        .width(28)
                        .margin({
                          bottom: 8
                        })
                      Text("生活缴费")
                        .fontSize(12)
                        .fontColor("#666")
                    }
                    .layoutWeight(1)

                    //一个链接 结束
                  }
                  .padding({top:20})
                  // 第二行
                  Row() {
                    //一个链接 开始
                    Column() {
                      Image($r("app.media.shourumingxi"))
                        .width(28)
                        .margin({
                          bottom: 8
                        })
                      Text("话费流量")
                        .fontSize(12)
                        .fontColor("#666")
                    }
                    .layoutWeight(1)

                    //一个链接 结束

                    //一个链接 开始
                    Column() {
                      Image($r("app.media.shangchaobianli"))
                        .width(28)
                        .margin({
                          bottom: 8
                        })
                      Text("商超便利")
                        .fontSize(12)
                        .fontColor("#666")
                    }
                    .layoutWeight(1)

                    //一个链接 结束

                    //一个链接 开始
                    Column() {
                      Image($r("app.media.zhangshangshangcheng"))
                        .width(28)
                        .margin({
                          bottom: 8
                        })
                      Text("掌上商城")
                        .fontSize(12)
                        .fontColor("#666")
                    }
                    .layoutWeight(1)

                    //一个链接 结束
                    //一个链接 开始
                    Column() {
                      Image($r("app.media.jifen"))
                        .width(28)
                        .margin({
                          bottom: 8
                        })
                      Text("积分")
                        .fontSize(12)
                        .fontColor("#666")
                    }
                    .layoutWeight(1)

                    //一个链接 结束
                    //一个链接 开始
                    Column() {
                      Image($r("app.media.gengduo"))
                        .width(28)
                        .margin({
                          bottom: 8
                        })
                      Text("全部")
                        .fontSize(12)
                        .fontColor("#666")
                    }
                    .layoutWeight(1)

                    //一个链接 结束
                  }
                  .padding({top:30})
                }
                .margin({top:-25})
                .backgroundColor(Color.White)
                .width(330)
                .height(150)
                .borderRadius({
                  topLeft:10,
                  topRight:10
                })

                // 快捷按钮区域 结束

                Column() {
                  //商品区
                  Column({ space: 10 }) {
                    // 精选美食
                    Column() {
                      Column(){
                        Row(){
                          Text("精选美食")
                            .fontSize(16)
                            .fontWeight(500)
                            .margin({ top: 20, bottom: 10, right:180 })
                            .backgroundColor("#F9D3A4")
                          Text("更多  >")
                            .fontSize(12)
                            .fontWeight(500)
                            .fontColor("#666")
                            .margin({ top: 20, bottom: 10, left:10 })}
                      }
                      Row(){
                        // 左
                        Column(){
                          Swiper(){
                            Image($r("app.media.chi"))
                              .borderRadius(10)
                            Image($r("app.media.ken"))
                              .borderRadius(10)
                            Image($r("app.media.nai"))
                              .borderRadius({ bottomLeft:10,bottomRight:10 }).borderRadius({ bottomLeft:10,bottomRight:10 })
                          }
                          .borderRadius(10)
                          .width("100%")
                          .height(220)
                          .padding({
                            top:12,
                            left:12,
                          })
                          .loop(true) // 开启循环
                          .autoPlay(true) // 自动播放
                          //定制小圆点
                          .indicator(
                            Indicator.dot()
                              .itemWidth(8)
                              .itemHeight(8)
                                // .color(Color.White)
                              .selectedItemWidth(8)
                              .selectedItemHeight(8)
                              .selectedColor(Color.White)
                          )
                        }
                        .layoutWeight(1)

                        // 右
                        Column() {
                          Row(){
                            Image($r("app.media.xicha"))
                              .width(48)
                            Column(){
                              Row(){
                                Text("喜茶")
                                  .fontSize(14)
                                Text("(保定曲阳惠友店)")
                                  .fontSize(13)
                                  .textOverflow({overflow:TextOverflow.Ellipsis})
                                  .maxLines(1)
                                  .width(45)
                              }
                              Row(){
                                Text("券")
                                  .fontSize(9)
                                  .fontColor("#ffffff")
                                  .backgroundColor("#FF7457")
                                  .width(13)
                                  .height(13)
                                  .borderRadius({topLeft:3,bottomLeft:3})
                                  .textAlign(TextAlign.Center)

                                Text("28抵30元")
                                  .fontColor("#EC5F13")
                                  .fontSize(10)
                                  .padding({left:5,right:3})
                              }
                              .borderRadius(5)
                              .border({
                                color:"#EC5F13",
                                width:1
                              })
                              .margin({top:5,right:3})


                            }
                          }
                          .padding({top:20,bottom:10})

                          Row(){
                            Image($r("app.media.xingbake"))
                              .width(38)
                              .margin({left:10})
                            Column(){
                              Row(){
                                Text("星巴克")
                                  .fontSize(14)
                                Text("(保定曲阳惠友店)")
                                  .fontSize(13)
                                  .textOverflow({overflow:TextOverflow.Ellipsis})
                                  .maxLines(1)
                                  .width(40)
                              }
                              Row(){
                                Text("券")
                                  .fontSize(9)
                                  .fontColor("#ffffff")
                                  .backgroundColor("#FF7457")
                                  .width(13)
                                  .height(13)
                                  .borderRadius({topLeft:3,bottomLeft:3})
                                  .textAlign(TextAlign.Center)

                                Text("36.9抵50元")
                                  .fontColor("#EC5F13")
                                  .fontSize(10)
                                  .padding({left:5,right:3})
                              }
                              .borderRadius(5)
                              .border({
                                color:"#EC5F13",
                                width:1
                              })
                              .margin({top:5,right:3})


                            }
                            .margin({left:3})
                          }
                          .padding({top:15,bottom:10})
                          Row(){
                            Image($r("app.media.mai"))
                              .width(38)
                              .margin({left:10})
                            Column(){
                              Row(){
                                Text("麦当劳")
                                  .fontSize(14)
                                Text("(保定曲阳惠友店)")
                                  .fontSize(13)
                                  .textOverflow({overflow:TextOverflow.Ellipsis})
                                  .maxLines(1)
                                  .width(40)
                              }
                              Row(){
                                Text("券")
                                  .fontSize(9)
                                  .fontColor("#ffffff")
                                  .backgroundColor("#FF7457")
                                  .width(13)
                                  .height(13)
                                  .borderRadius({topLeft:3,bottomLeft:3})
                                  .textAlign(TextAlign.Center)

                                Text("88.5抵165.5元")
                                  .fontColor("#EC5F13")
                                  .fontSize(8)
                                  .padding({left:3,right:3})
                              }
                              .borderRadius(5)
                              .border({
                                color:"#EC5F13",
                                width:1
                              })
                              .margin({top:5,right:5})


                            }
                            .margin({left:3})
                          }
                          .padding({top:15})
                        }
                        .width(160)
                        .height(210)
                        .backgroundColor("#fff")
                        .borderRadius(10)
                        .layoutWeight(1)
                        .alignItems(HorizontalAlign.Center)
                        .margin({ left: 15,right:10 ,top:10})
                      }
                    }
                    .borderRadius(10)
                    .linearGradient({
                      direction:GradientDirection.Right,
                      // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
                      colors: [
                        [0xF8F7FD, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
                        [0xFFCEBD, 1.0],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
                      ]
                    })
                    .width(320)
                    .height(280)
                    .margin({
                      left:10,top:20
                    })

                    //便民服务
                    Column(){
                      Column(){
                        Row(){
                          Text("便民服务")
                            .fontSize(16)
                            .fontWeight(500)
                            .margin({ top: 20, bottom: 10, right:190 })
                          Text("更多  >")
                            .fontSize(12)
                            .fontWeight(500)
                            .fontColor("#666")
                            .margin({ top: 20, bottom: 10, left:10 })}
                      }
                      Column(){
                        Row(){
                          //社保
                          Column(){
                            Text("社保")
                              .fontSize(14)
                              .margin({left:-70,bottom:5})
                            Text("信息查询 | 社保缴纳")
                              .fontSize(12)
                              .fontColor("#666")
                            Text("去查询")
                              .fontSize(10)
                              .width(45)
                              .height(18)
                              .textAlign(TextAlign.Center)
                              .borderRadius(10)
                              .margin({left:-50,top:7})
                              .border({
                                width:1
                              })
                          }
                          .width(145)
                          .height(80)
                          .backgroundColor("#FEFEFE")
                          .padding({top:10})
                          .borderRadius(20)
                          .margin({right:10})
                          //医保
                          Column(){
                            Text("医保")
                              .fontSize(14)
                              .margin({left:-70,bottom:5})
                            Text("余额查询 | 医保支付")
                              .fontSize(12)
                              .fontColor("#666")
                            Text("去查询")
                              .fontSize(10)
                              .width(45)
                              .height(18)
                              .textAlign(TextAlign.Center)
                              .borderRadius(10)
                              .margin({left:-50,top:7})
                              .border({
                                width:1
                              })
                          }
                          .width(145)
                          .height(80)
                          .backgroundColor("#FEFEFE")
                          .padding({top:10})
                          .borderRadius(20)
                        }
                        .margin({bottom:10})
                        Row(){
                          //住房公积金
                          Column(){
                            Text("住房公积金")
                              .fontSize(14)
                              .margin({left:-35,bottom:5})
                            Text("信息查询 | 业务办理")
                              .fontSize(12)
                              .fontColor("#666")
                            Text("去查询")
                              .fontSize(10)
                              .width(45)
                              .height(18)
                              .textAlign(TextAlign.Center)
                              .borderRadius(10)
                              .margin({left:-50,top:7})
                              .border({
                                width:1
                              })
                          }
                          .width(145)
                          .height(80)
                          .backgroundColor("#FEFEFE")
                          .padding({top:10})
                          .borderRadius(20)
                          .margin({right:10})
                          //个人信用报告
                          Column(){
                            Text("个人信用报告")
                              .fontSize(14)
                              .margin({left:-20,bottom:5})
                            Text("线上查询 | 下载保存")
                              .fontSize(12)
                              .fontColor("#666")
                            Text("去查询")
                              .fontSize(10)
                              .width(45)
                              .height(18)
                              .textAlign(TextAlign.Center)
                              .borderRadius(10)
                              .margin({left:-50,top:7})
                              .border({
                                width:1
                              })
                          }
                          .width(145)
                          .height(80)
                          .backgroundColor("#FEFEFE")
                          .padding({top:10})
                          .borderRadius(20)
                        }
                      }

                    }
                    .width(320)
                    .height(240)
                    .borderRadius(10)
                    .linearGradient({
                      // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
                      colors: [
                        [0xE0EDFE, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
                        [0xFFFFFF, 1.0],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
                      ]
                    })
                    .margin({
                      left:10,top:20
                    })

                    //生活缴费
                    Column(){
                      Column(){
                        Row(){
                          Text("生活缴费")
                            .fontSize(16)
                            .fontWeight(500)
                            .margin({ top: 20, bottom: 10, right:190 })
                          Text("更多  >")
                            .fontSize(12)
                            .fontWeight(500)
                            .fontColor("#666")
                            .margin({ top: 20, bottom: 10, left:10 })}
                      }
                      Column(){
                        Row(){
                          Image($r("app.media.dianfei"))
                            .width(30)
                          Text("电费")
                            .fontSize(15)
                            .padding({right:170})
                          Text("去添加")
                            .fontSize(13)
                            .width(50)
                            .height(22)
                            .borderRadius(10)
                            .textAlign(TextAlign.Center)
                            .border({
                              width:1
                            })
                        }
                        .backgroundColor("#F6F9FE")
                        .width(300)
                        .height(63)
                        .borderRadius(5)
                        .margin({bottom:10})
                        .padding({left:5})

                        Row(){
                          Image($r("app.media.shuifei"))
                            .width(30)
                          Text("水费")
                            .fontSize(15)
                            .padding({right:170})
                          Text("去添加")
                            .fontSize(13)
                            .width(50)
                            .height(22)
                            .borderRadius(10)
                            .textAlign(TextAlign.Center)
                            .border({
                              width:1
                            })
                        }
                        .backgroundColor("#F6F9FE")
                        .width(300)
                        .height(63)
                        .borderRadius(5)
                        .margin({bottom:10})
                        .padding({left:5})

                        Row(){
                          Image($r("app.media.ranqi"))
                            .width(25)
                          Text("燃气费")
                            .fontSize(15)
                            .padding({right:153,left:5})
                          Text("去添加")
                            .fontSize(13)
                            .width(50)
                            .height(22)
                            .borderRadius(10)
                            .textAlign(TextAlign.Center)
                            .border({
                              width:1
                            })
                        }
                        .backgroundColor("#F6F9FE")
                        .width(300)
                        .height(63)
                        .borderRadius(5)
                        .padding({left:10})
                      }
                    }
                    .width(320)
                    // .height(270)
                    .borderRadius(10)
                    .backgroundColor("#FFFFFF")
                    .margin({
                      left:10,top:20
                    })

                    //M+会员礼遇
                    Column(){
                      Column(){
                        Row(){
                          Text("M+会员礼遇")
                            .fontSize(16)
                            .fontWeight(500)
                            .margin({ top: 20, bottom: 10, right:165 })
                          Text("更多  >")
                            .fontSize(12)
                            .fontWeight(500)
                            .fontColor("#666")
                            .margin({ top: 20, bottom: 10, left:10 })}
                      }
                      Row(){
                        Image($r("app.media.shitingyouxiang"))
                          .width(150)
                        Column(){
                          Column(){
                            Text("健康金")
                              .fontSize(14)
                              .padding({top:10,bottom:10,right:13})

                            Text("100元保障")
                              .fontSize(12)
                              .fontColor("#67707F")
                          }
                          .backgroundColor("#F8F8F8")
                          .width(130)
                          .height(70)
                          .borderRadius(10)
                          .padding({right:50,top:10})
                          .margin({left:15,bottom:10})

                          Column(){
                            Text("生日礼")
                              .fontSize(14)
                              .padding({top:10,bottom:10,right:30})

                            Text("生日当月可享")
                              .fontSize(12)
                              .fontColor("#67707F")
                          }
                          .backgroundColor("#F8F8F8")
                          .width(130)
                          .height(70)
                          .borderRadius(10)
                          .padding({right:30,top:10})
                          .margin({left:15})
                        }
                      }
                      .padding({top:10})
                    }
                    .width(320)
                    .height(230)
                    .borderRadius(10)
                    .backgroundColor("#FFFFFF")
                    .margin({
                      left:10,top:20
                    })

                    //掌上商城
                    Column(){
                      Column(){
                        Row(){
                          Text("掌上商城")
                            .fontSize(16)
                            .fontWeight(500)
                            .margin({ top: 20, bottom: 10, right:175 })
                          Text("更多  >")
                            .fontSize(12)
                            .fontWeight(500)
                            .fontColor("#666")
                            .margin({ top: 20, bottom: 10, left:10 })}
                      }
                      Column(){
                        Row(){
                          Text("每日特惠")
                            .fontSize(13)
                            .backgroundColor("#FEEA93")
                            .margin({right:90,left:-70})
                          Text("精选商品")
                            .fontSize(13)
                            .backgroundColor("#FEEA93")
                        }
                        Row(){
                          Column(){
                            Image($r("app.media.putaogan"))
                              .width(50)
                              .backgroundColor("#FFFFFF")
                            Text("低价好物")
                              .fontSize(10)
                              .padding({top:5})
                          }
                          .margin({left:-20,right:15})
                          Column(){
                            Image($r("app.media.chouzhi"))
                              .width(57)
                              .backgroundColor("#FFFFFF")
                            Text("限时抢购")
                              .fontSize(10)
                              .padding({top:5})
                          }
                          .margin({right:20})
                          Column(){
                            Image($r("app.media.shouji1"))
                              .width(50)
                              .backgroundColor("#FFFFFF")
                            Text("11999元")
                              .fontSize(10)
                              .fontColor("#E33F43")
                              .width(50)
                              .height(12)
                              .textAlign(TextAlign.Center)
                              .backgroundColor("#FDF1F1")
                              .borderRadius(7)
                              .margin({top:5})
                          }
                          .margin({right:15})
                          Column(){
                            Image($r("app.media.shouji2"))
                              .width(50)
                              .backgroundColor("#FFFFFF")
                            Text("4989元")
                              .fontSize(10)
                              .fontColor("#E33F43")
                              .width(50)
                              .height(12)
                              .textAlign(TextAlign.Center)
                              .backgroundColor("#FDF1F1")
                              .borderRadius(7)
                              .margin({top:5})
                          }
                          .margin({right:-20})
                        }
                        .padding({top:20})

                      }
                      .width(300)
                      .height(130)
                      .backgroundColor("#FFFFFF")
                      .padding({top:15})
                      .borderRadius(20)
                    }
                    .width(320)
                    .height(200)
                    .borderRadius(10)
                    .linearGradient({
                      // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
                      direction:GradientDirection.Right,
                      colors: [
                        [0xE8E6FC, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
                        [0xBDD0F8, 1.0],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
                      ]
                    })

                    //周票房榜
                    Column(){
                      Column(){
                        Row(){
                          Text("周票房榜")
                            .fontSize(16)
                            .fontWeight(500)
                            .margin({ top: 20, bottom: 10, right:175 })
                          Text("更多  >")
                            .fontSize(12)
                            .fontWeight(500)
                            .fontColor("#666")
                            .margin({ top: 20, bottom: 10, left:10 })}
                      }
                      Scroll(){
                        Row({space:15}){
                          //1
                          Column(){
                            Image($r("app.media.dianying1"))
                              .width(70)
                              .borderRadius(5)
                            Text("好东西")
                              .fontSize(12)
                              .margin({top:3,left:-15})
                            Text("购票")
                              .fontSize(10)
                              .width(30)
                              .textAlign(TextAlign.Center)
                              .borderRadius(15)
                              .fontColor(Color.White)
                              .backgroundColor("#FF814D")
                              .margin({top:3,left:-15})
                            Text("周票房1.42亿")
                              .fontSize(9)
                              .fontColor(Color.White)
                              .fontWeight(FontWeight.Bold)
                              .position({x:5,y:90})
                          }
                          .margin({left:15})
                          //2
                          Column(){
                            Image($r("app.media.dianying2"))
                              .width(70)
                              .borderRadius(5)
                            Text("胜券在握")
                              .fontSize(12)
                              .margin({top:3,left:-10})
                            Text("购票")
                              .fontSize(10)
                              .width(30)
                              .textAlign(TextAlign.Center)
                              .borderRadius(15)
                              .fontColor(Color.White)
                              .backgroundColor("#FF814D")
                              .margin({top:3,left:-25})
                            Text("周票房7,351万")
                              .fontSize(9)
                              .fontColor(Color.White)
                              .fontWeight(FontWeight.Bold)
                              .position({x:5,y:90})

                          }
                          //3
                          Column(){
                            Image($r("app.media.dianying3"))
                              .width(70)
                              .borderRadius(5)
                            Text("蜡笔小新：我们的恐龙日记")
                              .textOverflow({ overflow:TextOverflow.Ellipsis })
                              .maxLines(1)
                              .width(70)
                              .fontSize(12)
                              .margin({top:3})
                            Text("购票")
                              .fontSize(10)
                              .width(30)
                              .textAlign(TextAlign.Center)
                              .borderRadius(15)
                              .fontColor(Color.White)
                              .backgroundColor("#FF814D")
                              .margin({top:3,left:-40})
                            Text("周票房6,249万")
                              .fontSize(9)
                              .fontColor(Color.White)
                              .fontWeight(FontWeight.Bold)
                              .position({x:5,y:90})
                          }
                          //4
                          Column(){
                            Image($r("app.media.dianying2"))
                              .width(70)
                              .borderRadius(5)
                            Text("角斗士2")
                              .fontSize(12)
                              .margin({top:3,left:-15})
                            Text("购票")
                              .fontSize(10)
                              .width(30)
                              .textAlign(TextAlign.Center)
                              .borderRadius(15)
                              .fontColor(Color.White)
                              .backgroundColor("#FF814D")
                              .margin({top:3,left:-30})
                            Text("周票房2,211万")
                              .fontSize(9)
                              .fontColor(Color.White)
                              .fontWeight(FontWeight.Bold)
                              .position({x:5,y:90})
                          }
                          //5
                          Column(){
                            Image($r("app.media.dianying5"))
                              .width(70)
                              .borderRadius(5)
                            Text("毒液：最后一舞")
                              .textOverflow({overflow:TextOverflow.Ellipsis})
                              .maxLines(1)
                              .width(70)
                              .fontSize(12)
                              .margin({top:3})
                            Text("购票")
                              .fontSize(10)
                              .width(30)
                              .textAlign(TextAlign.Center)
                              .borderRadius(15)
                              .fontColor(Color.White)
                              .backgroundColor("#FF814D")
                              .margin({top:3,left:-40})
                            Text("周票房2,201万")
                              .fontSize(9)
                              .fontColor(Color.White)
                              .fontWeight(FontWeight.Bold)
                              .position({x:5,y:90})

                          }
                          //6
                          Column(){
                            Image($r("app.media.dianying6"))
                              .width(73)
                              .borderRadius(5)
                            Text("鸳鸯楼·惊魂")
                              .fontSize(12)
                              .margin({top:3})
                            Text("购票")
                              .fontSize(10)
                              .width(30)
                              .textAlign(TextAlign.Center)
                              .borderRadius(15)
                              .fontColor(Color.White)
                              .backgroundColor("#FF814D")
                              .margin({top:3,left:-35})
                            Text("周票房1,971万")
                              .fontSize(9)
                              .fontColor(Color.White)
                              .fontWeight(FontWeight.Bold)
                              .position({x:5,y:87})

                          }
                          //7
                          Column(){
                            Image($r("app.media.dianying2"))
                              .width(70)
                              .borderRadius(5)
                            Text("焚城")
                              .fontSize(12)
                              .margin({top:3,left:-40})
                            Text("购票")
                              .fontSize(10)
                              .width(30)
                              .textAlign(TextAlign.Center)
                              .borderRadius(15)
                              .fontColor(Color.White)
                              .backgroundColor("#FF814D")
                              .margin({top:3,left:-35})
                            Text("周票房1,862万")
                              .fontSize(9)
                              .fontColor(Color.White)
                              .fontWeight(FontWeight.Bold)
                              .position({x:5,y:90})
                          }
                          //8
                          Column(){
                            Image($r("app.media.dianying8"))
                              .width(70)
                              .borderRadius(5)
                            Text("哈利波特与死亡圣斗士")
                              .textOverflow({overflow:TextOverflow.Ellipsis})
                              .width(70)
                              .maxLines(1)
                              .fontSize(12)
                              .margin({top:3})
                            Text("购票")
                              .fontSize(10)
                              .width(30)
                              .textAlign(TextAlign.Center)
                              .borderRadius(15)
                              .fontColor(Color.White)
                              .backgroundColor("#FF814D")
                              .margin({top:3,left:-35})
                            Text("周票房1,525万")
                              .fontSize(9)
                              .fontColor(Color.White)
                              .fontWeight(FontWeight.Bold)
                              .position({x:5,y:90})

                          }
                          //9
                          Column(){
                            Image($r("app.media.dianying9"))
                              .width(70)
                              .borderRadius(5)
                            Text("那个不为人知的故事")
                              .textOverflow({overflow:TextOverflow.Ellipsis})
                              .maxLines(1)
                              .width(70)
                              .fontSize(12)
                              .margin({top:3})
                            Text("购票")
                              .fontSize(10)
                              .width(30)
                              .textAlign(TextAlign.Center)
                              .borderRadius(15)
                              .fontColor(Color.White)
                              .backgroundColor("#FF814D")
                              .margin({top:3,left:-35})
                            Text("周票房536万")
                              .fontSize(9)
                              .fontColor(Color.White)
                              .fontWeight(FontWeight.Bold)
                              .position({x:5,y:87})

                          }
                          //10
                          Column(){
                            Image($r("app.media.dianying10"))
                              .width(70)
                              .borderRadius(5)
                            Text("哈利·波特与混血王子")
                              .textOverflow({overflow:TextOverflow.Ellipsis})
                              .maxLines(1)
                              .width(70)
                              .fontSize(12)
                              .margin({top:3})
                            Text("购票")
                              .fontSize(10)
                              .width(30)
                              .textAlign(TextAlign.Center)
                              .borderRadius(15)
                              .fontColor(Color.White)
                              .backgroundColor("#FF814D")
                              .margin({top:3,left:-35})
                            Text("周票房521万")
                              .fontSize(9)
                              .fontColor(Color.White)
                              .fontWeight(FontWeight.Bold)
                              .position({x:5,y:87})

                          }
                        }
                        .padding({left:5})
                        .width(890)

                      }
                      .scrollable(ScrollDirection.Horizontal)
                      .padding({top:7})

                    }
                    .width(320)
                    .height(200)
                    .borderRadius(10)
                    .linearGradient({
                      // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
                      direction:GradientDirection.Right,
                      colors: [
                        [0xFFFFFF, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
                        [0xF9E2B8, 0.3],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
                      ]
                    })
                    // 所有商品
                    Scroll() {
                      Column() {
                        Text("更多精彩")
                          .fontSize(16)
                          .fontWeight(500)
                          .margin({ top: 20, bottom: 10, right:175 })
                        // 显示影片列表
                        ForEach(this.sellers, (seller: SellersModel, index) => {
                          ListItem() {
                            Row() {
                              Image($r(`${seller.images}`))
                                .width("33%")
                                .margin({ left: 5 });

                              Column({ space: 5 }) {
                                Text(seller.title)
                                  .fontSize(15)
                                  .fontWeight(FontWeight.Bold)
                                  .fontColor('#333')
                                  .ellipsisTextOverFlow(2);

                                Text(seller.price)
                                  .fontSize(13)
                                  .fontColor("#5ce38f14")
                                  .margin({ left: -160 });

                                Text(seller.leixing)
                                  .fontSize(13)
                                  .fontColor("#5ce38f14")
                                  .margin({ left: -160 });

                                Text(seller.grade)
                                  .fontSize(13)
                                  .fontColor("#5ce38f14")
                                  .margin({ left: -160 });
                              }
                              .width("67%");
                            }
                            .height(130)
                            .backgroundColor("#fff1f6ef")
                            .borderStyle(BorderStyle.Solid)
                            .borderWidth(3)
                            .borderColor("#a9dedbd5")
                            .margin({ bottom: 10 });
                          }
                        });

                        // 加载更多视图
                        this.getLoadMoreView()

                      }
                    }
                    .margin({top:10})
                    .width("100%")
                    .height("100%")
                    .onReachEnd(() => {
                      console.log('触底');
                      if (!this.isLoading && this.hasMoreData) {
                        this.isLoading = true;  // 设置加载状态
                        this.loadMessage = '正在加载商品信息...';  // 设置加载消息
                        this.page++; // 增加页码
                        this.getSellers(); // 加载更多数据
                      }
                    });

                  }
                  .backgroundColor("#F8F8F8")
                  // .height('100%')
                  .width("100%")
                  .borderRadius({
                    topLeft: 20,
                    topRight: 20
                  })


                }
                // .height("300%")
                .width("100%")
                .padding({
                  bottom: 60
                })
              }
            }
            .width('100%')
            .height('100%')

            // 初期需要加上这个，要不看不到1的stack
            // .zIndex(2)

          }
          .height('100%')
          .width('100%')
          .zIndex(1)
          .backgroundColor("#F8F8F8")
        }
      }
      .tabBar(this.myBuilder(2,'生活',$r('app.media.shenghuo'),$r('app.media.shequjihuo')))
      TabContent(){
        Stack({
          alignContent:Alignment.Bottom
        }){
          Stack({alignContent:Alignment.Top}){
            //顶部退出区域
            Row(){
              Image($r("app.media.tuichu"))
                .width(25)
                .margin({
                  right:200
                })
              Image($r("app.media.sousuo"))
                .width(25)
                .margin({
                  right:15
                })
              Image($r("app.media.shezhi"))
                .width(25)
                .margin({
                  right:15
                })
              Image($r("app.media.xiaoxi"))
                .width(25)
            }
            .zIndex(2)
            Scroll(){
              Column(){
                //头像部分
                Row(){
                  Image($r("app.media.wodejihuo"))
                    .width(50)
                  Column(){
                    Text("***")
                      .fontSize(20)
                      .margin({
                        left:-20
                      })
                    Text("个人主页 >")
                      .fontSize(12)
                      .fontColor("#939196")
                      .margin({
                        left:10
                      })
                  }
                  .margin({
                    right:30
                  })
                  Column(){
                    Row(){
                      Image($r("app.media.hongbao"))
                        .width(15)
                      Text("点击领福利>")
                        .fontSize(10)
                        .fontColor("#A18B6C")
                    }
                    .padding(3)
                    .borderRadius(10)
                    .backgroundColor("#FFFFFF")
                    Image($r("app.media.VIP"))
                      .width(60)
                      .margin({
                        top:5
                      })
                  }
                  .margin({
                    left:100,
                  })
                }
                //银行卡部分
                Row(){
                  Column(){
                    Text("1")
                      .fontSize(20)
                      .fontWeight(FontWeight.Medium)
                    Text("银行卡")
                      .fontSize(12)
                      .fontColor("#86878C")
                  }
                  .layoutWeight(1)
                  Column(){
                    Text("0")
                      .fontSize(20)
                      .fontWeight(FontWeight.Medium)
                    Text("待办")
                      .fontSize(12)
                      .fontColor("#86878C")
                  }
                  .layoutWeight(1)
                  Column(){
                    Text("5")
                      .fontSize(20)
                      .fontWeight(FontWeight.Medium)
                    Text("卡劵")
                      .fontSize(12)
                      .fontColor("#86878C")
                  }
                  .layoutWeight(1)
                  Column(){
                    Text("--")
                      .fontSize(20)
                      .fontWeight(FontWeight.Medium)
                    Text("积分")
                      .fontSize(12)
                      .fontColor("#86878C")
                  }
                  .layoutWeight(1)
                }
                .margin({
                  top:15
                })
                //导航预览
                Row(){
                  Column(){
                    Image($r("app.media.yingpiao"))
                      .width(30)
                    Text("影票")
                      .fontSize(12)
                      .margin({
                        top:10
                      })
                  }
                  .layoutWeight(1)
                  Column(){
                    Image($r("app.media.zhuanzhang"))
                      .width(25)
                    Text("转账")
                      .fontSize(12)
                      .margin({
                        top:13
                      })
                  }
                  .layoutWeight(1)
                  Column(){
                    Image($r("app.media.licai"))
                      .width(25)
                    Text("理财")
                      .fontSize(12)
                      .margin({
                        top:13
                      })
                  }
                  .layoutWeight(1)
                  Column(){
                    Image($r("app.media.jijin"))
                      .width(25)
                    Text("基金")
                      .fontSize(12)
                      .margin({
                        top:12
                      })
                  }
                  .layoutWeight(1)
                  Column(){
                    Image($r("app.media.quanbu"))
                      .width(25)
                    Text("全部")
                      .fontSize(12)
                      .margin({
                        top:13
                      })
                  }
                  .layoutWeight(1)
                }
                .margin({
                  top:20
                })
                .borderRadius(10)
                .width(330)
                .backgroundColor("#fff")
                .padding(10)
                Column(){
                  //账户总览
                  Column(){
                    Row(){
                      Text("账户总览")
                        .fontSize(18)
                        .fontColor(Color.White)
                        .fontWeight(FontWeight.Medium)
                      Image($r("app.media.bukekan"))
                        .width(20)
                        .margin({
                          left:10
                        })
                    }
                    .margin({
                      top:10,
                      left:-180
                    })
                    Row(){
                      Column(){
                        Text("总资产")
                          .fontSize(13)
                          .fontColor(Color.White)
                          .margin({
                            left:-15
                          })
                        Text("******")
                          .fontSize(25)
                          .fontColor(Color.White)
                          .margin({
                            left:10,
                            top:5
                          })
                      }
                      .margin({
                        right:160
                      })
                      Column(){
                        Text("昨日收益")
                          .fontSize(13)
                          .fontColor(Color.White)
                          .margin({
                            right:-10
                          })
                        Text("******")
                          .fontSize(25)
                          .fontColor(Color.White)
                          .margin({
                            top:5
                          })
                      }
                    }
                    .margin({
                      top:15
                    })
                  }
                  .borderRadius(10)
                  .linearGradient({
                    direction:GradientDirection.Right,
                    // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
                    colors: [
                      [0x676F94, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
                      [0x9CACC6, 2.5],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
                    ]})
                  .padding(15)
                  Column(){
                    Row(){
                      Image($r("app.media.red"))
                        .width(5)
                        .margin({
                          right:10
                        })
                      Text("活期余额转朝朝宝，直接付，天天计收益>")
                        .fontColor("#818183")
                        .fontSize(12)
                    }
                    .padding(10)
                    .width(335)
                    .borderRadius(10)
                  }
                  .height(40)
                }
                .margin({
                  top:10,
                  bottom:10
                })
                .borderRadius(10)
                .backgroundColor("#ffffff")
                //本月收支
                Column(){
                  Text("本月收支")
                    .fontSize(18)
                    .fontWeight(FontWeight.Medium)
                    .margin({
                      top:8,
                      left:-220
                    })
                  Row(){
                    Column(){
                      Text("支出")
                        .fontSize(12)
                        .fontColor("#808080")
                        .margin({
                          left:-33
                        })
                      Text("******")
                        .fontSize(23)
                        .margin({
                          left:4,
                          top:5
                        })
                    }
                    .margin({
                      right:175
                    })
                    Column(){
                      Text("收入")
                        .fontSize(12)
                        .fontColor("#808080")
                        .margin({
                          right:-33
                        })
                      Text("******")
                        .fontSize(23)
                        .margin({
                          top:5
                        })
                    }
                  }
                  .margin({
                    top:15
                  })
                  Row(){
                    Divider()
                      .strokeWidth(8)
                      .color('#FC8356')
                      .width(240)
                      .borderRadius({topLeft:50,bottomLeft:50})

                    Divider()
                      .strokeWidth(8)
                      .color('#728ED3')
                      .width(60)
                      .borderRadius({topRight:10,bottomRight:10})
                  }
                  .margin({
                    top:10,
                    bottom:20
                  })

                  Divider()
                    .width(300)
                    .strokeWidth(2)
                    .color('#ffdddbdb')
                    .borderRadius(10)

                  Row(){
                    Text("10月结余******")
                      .fontSize(12)
                      .fontColor("#828282")
                      .margin({
                        right:190
                      })
                    Text("查看")
                      .fontSize(12)
                      .fontColor("#828282")
                  }
                  .margin({
                    top:12
                  })
                }
                .padding(15)
                .borderRadius(10)
                .backgroundColor(Color.White)
                //申请信用卡
                Column(){
                  Text("申请信用卡")
                    .fontSize(18)
                    .margin({
                      top:10,
                      left:-205
                    })
                  Row(){
                    Column(){
                      Row(){
                        Text("办理招行信用卡")
                          .fontSize(12)
                          .fontWeight(FontWeight.Medium)
                          .margin({
                            left:10
                          })
                        Text("领新户礼")
                          .fontSize(7)
                          .fontColor(Color.White)
                          .borderRadius({
                            topLeft:10,
                            topRight:10,
                            bottomRight:10
                          })
                          .linearGradient({
                            direction:GradientDirection.Right,
                            // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
                            colors: [
                              [0xF94E39, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
                              [0xFB8344, 2.5],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
                            ]})
                          .padding(2)
                          .margin({
                            left:5
                          })
                      }
                      Text("最高五万额，年费可免")
                        .fontSize(12)
                        .fontColor("#808080")
                        .margin({
                          top:10,
                          left:7
                        })
                    }
                    .margin({
                      top:20,
                      right:100
                    })
                    Image($r("app.media.xinyongka"))
                      .width(80)
                  }
                }
                .height(140)
                .borderRadius(10)
                .backgroundColor(Color.White)
                .padding(10)
                .margin({
                  top:10
                })
                //我的贷款
                Column(){
                  Text("我的贷款")
                    .fontSize(18)
                    .margin({
                      top:10,
                      left:-220
                    })
                  Row(){
                    Column(){
                      Row(){
                        Text("最高可借30万")
                          .fontSize(12)
                          .fontWeight(FontWeight.Medium)
                          .margin({
                            left:-45
                          })
                      }
                      Text("年利率(单利)低至3.4%")
                        .fontSize(12)
                        .fontColor("#808080")
                        .margin({
                          top:10
                        })
                    }
                    .margin({
                      top:20,
                      right:100
                    })
                    Image($r("app.media.daikuan"))
                      .width(70)
                  }
                  Row(){
                    Text("获取额度")
                      .fontSize(12)
                      .fontColor("#7D9FC7")
                      .margin({
                        left:-10,
                        right:180
                      })
                    Text("提款88折")
                      .fontSize(12)
                      .fontColor("#B1AFBC")
                  }
                  .margin({
                    top:10
                  })
                }
                .height(160)
                .width(330)
                .borderRadius(10)
                .backgroundColor(Color.White)
                .padding(10)
                .margin({
                  top:10
                })
                //五险一金
                Column(){
                  Text("五险一金")
                    .fontSize(18)
                    .fontWeight(FontWeight.Medium)
                    .margin({
                      top:10,
                      left:-220
                    })
                  Row(){
                    Column(){
                      Image($r("app.media.yibao"))
                        .width(40)
                      Text("医保")
                        .fontSize(12)
                        .margin({
                          top:10
                        })
                      Text("去查询")
                        .fontSize(12)
                        .fontColor("#6F98CA")
                        .margin({
                          top:5
                        })
                    }
                    .layoutWeight(1)
                    Column(){
                      Image($r("app.media.shebao"))
                        .width(40)
                      Text("社保")
                        .fontSize(12)
                        .margin({
                          top:10
                        })
                      Text("去查询")
                        .fontSize(12)
                        .fontColor("#6F98CA")
                        .margin({
                          top:5
                        })
                    }
                    .layoutWeight(1)
                    Column(){
                      Image($r("app.media.zhufanggongjijin"))
                        .width(40)
                      Text("住房公积金")
                        .fontSize(12)
                        .margin({
                          top:10
                        })
                      Text("去查询")
                        .fontSize(12)
                        .fontColor("#6F98CA")
                        .margin({
                          top:5
                        })
                    }
                    .layoutWeight(1)
                  }
                  .margin({
                    top:15
                  })
                  Row(){
                    Image($r("app.media.yanglaojin"))
                      .width("45%")
                      .margin({
                        right:10
                      })
                    Text("个人养老金")
                      .fontSize(12)
                      .position({x:15,y:10})
                    Image($r("app.media.beilaozhanghu"))
                      .width("45%")
                    Text("备老账户")
                      .fontSize(12)
                      .position({x:165,y:10})
                  }
                  .margin({
                    top:10
                  })
                }
                .width(330)
                .height(205)
                .borderRadius(10)
                .backgroundColor("#FFFFFF")
                .padding(10)
                .margin({
                  top:10
                })
                //全资产
                Row() {
                  Column() {
                    Text("全资产")
                      .fontSize(18)
                      .fontWeight(FontWeight.Medium)
                      .margin({
                        right: 90, left: 5
                      })
                    Text("添加外行资产")
                      .fontSize(13)
                      .fontColor("#666")
                      .margin({
                        left: -50, top: 30,
                      })
                    Text("盘点真实财富状况")
                      .fontSize(13)
                      .fontColor("#666")
                      .margin({
                        left: -25, top: 8
                      })
                  }
                  Image($r("app.media.quanzichan"))
                    .width(150)
                    .position({
                      x: 100, y: 20
                    })
                    .margin({
                      bottom: 20, left: 50
                    })
                }
                .borderRadius(10)
                .backgroundColor("#fffffcfc")
                .width(330)
                .height(130)
                .margin({
                  top: 15
                })
                .padding(10)
                //更多服务
                Text("更多服务")
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                  .margin({
                    top: 20, left: -230, bottom: 10
                  })
                //第一行
                Row() {
                  Column() {
                    Text("数字人民币")
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .margin({ top: 15, left: -50 })
                    Image($r("app.media.renminbi"))
                      .width(50)
                      .margin({
                        left: -80, top: 20, bottom: 5
                      })
                    Row(){
                      Text("招商银行数字人民币")
                        .textOverflow({overflow:TextOverflow.Ellipsis})
                        .maxLines(1)
                        .fontSize(13)
                        .width(90)
                        .margin({
                          top: 10,
                          bottom: 5,
                          left:10
                        })
                      Text("(一类钱包)")
                        .fontSize(13)
                        .fontColor("#666666")
                        .margin({
                          left:-5
                        })
                    }
                    Text("0101 **** **** 0227")
                      .fontSize(13)
                      .fontColor("#666666")
                      .margin({ top: 4, left: -22 })
                  }
                  .borderRadius(10)
                  .backgroundColor("#ffffffff")
                  .width(165)
                  .height(180)
                  .margin({
                    right: 10
                  })
                  Column() {
                    Text("关注的房产")
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .margin({ top: 15, left: -40 })
                    Text("关注更多楼盘价格信息")
                      .fontSize(13)
                      .fontColor("#666666")
                      .margin({ top: 20, left: 10 })

                    Text("去看看")
                      .fontSize(13)
                      .fontColor("#007AFF")
                      .margin({ top: 10, left: -80 })
                  }
                  .borderRadius(10)
                  .backgroundColor("#ffffffff")
                  .width(160)
                  .height(180)
                }
                //第二行
                Row() {
                  Column() {
                    Text("小招")
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .margin({ top: 10, left: -98 })
                    Row() {
                      Column() {
                        Text("智能财富助理")
                          .fontWeight(FontWeight.Medium)
                          .fontSize(12)
                          .margin({ top: 8, left: 15 })

                        Text("7*24小时在线")
                          .fontSize(11)
                          .fontColor("#666666")
                          .margin({ top: 4, left: 15 })
                      }
                      Image($r("app.media.xiaozhao"))
                        .width(30)
                        .position({ x: -17, y: 8 })
                    }
                    .margin({
                      top: 10
                    })
                    Text("你好，有什么可以帮到你？")
                      .fontSize(12)
                      .fontColor("#333333")
                      .margin({ top: 20, left: 5 })
                      .backgroundColor("#14333333")
                      .borderRadius(10)
                      .width(130)
                      .padding(15)
                  }
                  .borderRadius(10)
                  .backgroundColor("#ffffffff")
                  .width(160)
                  .height(180)
                  .margin({
                    top: 10,right:10
                  })
                  Column() {
                    Text("我的网点")
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .margin({left: -70 })
                    Row() {
                      Image($r("app.media.zstubiao"))
                        .width(20)
                        .position({ x:-10,y: 20 })
                      Text("河北雄安分行营业部")
                        .textOverflow({overflow:TextOverflow.Ellipsis})
                        .maxLines(1)
                        .fontSize(13)
                        .fontColor("#666666")
                        .margin({
                          top: 20,
                          left:-20
                        })
                        .padding({
                          left:30,
                          right:30
                        })
                      Text("推荐")
                        .fontSize(10)
                        .fontColor("#ffa94646")
                        .padding(2)
                        .margin({
                          left:-35,
                          right:-15,
                          top:20
                        })
                        .borderStyle(BorderStyle.Solid)
                        .borderColor(Color.Red)
                        .borderWidth(1)
                        .borderRadius(5)
                    }
                    Text("【重要提醒】社保账户变动查询>>")
                      .textOverflow({overflow:TextOverflow.Ellipsis})
                      .maxLines(1)
                      .fontSize(13)
                      .fontColor("#ff0a0a0a")
                      .padding({
                        left:10
                      })
                      .margin({ top: 10})
                    Row() {
                      Text("点击查询账户明细")
                        .fontSize(13)
                        .fontColor("#99323334")
                        .margin({
                          top: 10
                        })
                      Image($r("app.media.shou"))
                        .width(15)
                        .margin({
                          top:7,
                          left:5,
                          right:-5
                        })
                    }
                  }
                  .borderRadius(10)
                  .backgroundColor("#ffffffff")
                  .width(160)
                  .height(180)
                  .margin({
                    top: 10
                  })
                  .padding(10)
                }
                //第三行
                Row() {
                  Column() {
                    Text("风险评估")
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .margin({ top: 10, left: -70, bottom: 30 })
                    Image($r("app.media.fengxianpinggu"))
                      .width(50)
                      .position({
                        x: 20, y: 40
                      })
                    Text("A2谨慎型")
                      .fontWeight(FontWeight.Medium)
                      .fontSize(13)
                      .fontColor("#ff111111")
                      .margin({ top: 50, left: -70 })
                    Text("有效期至2025-07-16")
                      .fontSize(12)
                      .fontColor("#666666")
                      .margin({ top: 10, left: -10 })
                  }
                  .borderRadius(10)
                  .backgroundColor("#ffffffff")
                  .width(160)
                  .height(180)
                  .margin({
                    top: 10
                  })
                  Column() {
                    Text("购车分期")
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .margin({ top: 10, left: -55 })
                    Text("最高可申请150万元")
                      .fontSize(13)
                      .fontColor("#666666")
                      .margin({ top: 10, left: -8 })
                    Text("测额度")
                      .fontSize(13)
                      .fontColor("#007AFF")
                      .margin({ top: 8, left: -80 })
                    Row() {
                      Text("去选车")
                        .fontSize(13)
                        .fontColor("#ff0f0f10")
                        .margin({ top: 54, left: 10 })
                        .backgroundColor("#11131313")
                        .width(130)
                        .height(30)
                        .padding({
                          left: 10
                        })
                        .borderRadius(5)
                      Image($r("app.media.dayuhao"))
                        .width(10)
                        .position({ x: 120, y: 65 })
                    }
                    .margin({
                      left:-10
                    })
                  }
                  .borderRadius(10)
                  .backgroundColor("#ffffffff")
                  .width(160)
                  .height(180)
                  .margin({
                    left: 10, top: 10
                  })
                }
                //第四行
                Column() {
                  Text("业务办理")
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .margin({left:-70,bottom:15})
                  Row() {
                    Column(){
                      Image($r("app.media.wangdianyuyue"))
                        .width(30)
                        .position({ y: -5 })
                      Text("网点预约")
                        .fontSize(13)
                        .margin({left:-12,top:30})
                    }
                    Column(){
                      Image($r("app.media.shouju"))
                        .width(30)
                        .position({ x: 30, y: -5})
                      Text("电子收据")
                        .fontSize(13)
                        .margin({left:20,top:30})
                    }
                  }
                  .margin({
                    top: 10
                  })
                  Row() {
                    Column(){
                      Image($r("app.media.liushuidayin"))
                        .width(30)
                        .position({ y: 10 })
                      Text("流水打印")
                        .fontSize(13)
                        .margin({left:-12,top:45})
                    }
                    Column(){
                      Image($r("app.media.cunkuanzhengming"))
                        .width(30)
                        .position({ x: 30, y: 10 })
                      Text("存款证明")
                        .fontSize(13)
                        .margin({left:20,top:45})
                    }
                  }
                  .margin({
                    top:10
                  })
                }
                .borderRadius(10)
                .backgroundColor("#ffffffff")
                .width(160)
                .height(180)
                .padding(10)
                .margin({
                  left:-170,top:10
                })
              }
            }
            .margin({
              top:40
            })
          }
          .height('100%')
          .width('100%')
          .linearGradient({
            direction:GradientDirection.Bottom,
            // 0点方向顺时针旋转为正向角度，线性渐变起始角度的默认值为180°
            colors: [
              [0xF6F3FE, 0.0], // 颜色断点1的颜色和比重，对应组件在180°方向上的起始位置
              [0xF8F8F8, 2.5],// 颜色断点2的颜色和比重，对应组件在180°方向上的终点位置
            ]})
        }
        // Text('我的内容')
      }
      .tabBar(this.myBuilder(3,'我的',$r('app.media.wode'),$r('app.media.wodejihuo')))
    }
    .onChange((index: number) =>{
      this.selectedIndex = index
    })
    .animationDuration(0)
    .scrollable(false)
    .height('100%')
    .width('100%')
    .backgroundColor("#F8F8F8")
  }
}