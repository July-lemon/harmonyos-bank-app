import { promptAction, router } from '@kit.ArkUI';
import axios, { AxiosError, AxiosResponse } from '@ohos/axios';
import { SellersModel } from '../model/SellerModel';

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
struct Index {
  @State private sellers: SellersModel[] = [];  // 存储商品列表
  @State private isLoading: boolean = false;      // 是否正在加载
  @State private page: number = 1;                 // 当前页数
  @State private pageSize: number = 5;             // 每页显示的条数（初始为 5）
  @State private hasMoreData: boolean = true;      // 是否还有更多数据
  @State private loadMessage: string = '';         // 触底时显示的消息

  // 获取后端基金数据
  async getSellers() {
    this.isLoading = true; // 设置加载状态
    this.loadMessage = '正在加载基金信息...'; // 显示加载中的消息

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
        this.loadMessage = '没有更多基金信息了。'; // 显示没有更多数据的消息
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

  build() {
    Scroll() {

      Column() {
        Text("更多精彩")
          .fontSize(16)
          .fontWeight(500)
          .margin({ top: 20, bottom: 10, right:200 })
        // 显示影片列表
        ForEach(this.sellers, (seller: SellersModel, index) => {
          ListItem() {
            Row() {
              Image($r(`${seller.images}`))
                .width("33%")
                .margin({ left: 5 });

              Column({ space: 5 }) {
                Text(seller.title)
                  .textAlign(TextAlign.Center)
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333')
                  .ellipsisTextOverFlow(2);

                Row(){
                  Text(seller.leixing)
                    .fontSize(13)
                    .fontColor("#5ce38f14")
                    .layoutWeight(1)
                    // .margin({ left: -160 });

                  Text(seller.grade)
                    .fontSize(13)
                    .fontColor("#5ce38f14")
                    .layoutWeight(1)
                }
                .justifyContent(FlexAlign.SpaceBetween)

                Text(seller.price)
                  .fontSize(13)
                  .fontColor("#5ce38f14")
                  .margin({ left: -160 });

                // Text(seller.leixing)
                //   .fontSize(13)
                //   .fontColor("#5ce38f14")
                //   .margin({ left: -160 });
                //
                // Text(seller.grade)
                //   .fontSize(13)
                //   .fontColor("#5ce38f14")
                //   .margin({ left: -160 });
              }
              .width("67%");
            }
            .height(100)
            .borderRadius(10)
            .backgroundColor("#fff")
            .borderStyle(BorderStyle.Solid)
            .borderWidth(3)
            .borderColor("#a9dedbd5")
            .margin({ bottom: 10,right:12,left:20 });
          }
        });

        // 加载更多视图
        this.getLoadMoreView()

      }
    }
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
}
