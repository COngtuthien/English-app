/// Vietnamese guides for IELTS Academic Writing task / essay types (original content).
class TypeGuide {
  final String code;
  final String name;
  final String nameVi;
  final String recognise;
  final String structure;
  final List<String> tips;
  final String sampleQuestion;
  const TypeGuide(this.code, this.name, this.nameVi, this.recognise, this.structure, this.tips, this.sampleQuestion);
}

const task2Guides = [
  TypeGuide(
    'opinion',
    'Opinion (Agree / Disagree)',
    'Nêu quan điểm – Đồng ý hay không',
    'Đề kết thúc bằng "To what extent do you agree or disagree?" hoặc "Do you agree or disagree?".',
    'Mở bài (paraphrase + quan điểm rõ ràng) → Thân bài 1 (lý do chính) → Thân bài 2 (lý do thứ hai hoặc nhượng bộ – phản bác) → Kết bài (nhắc lại quan điểm).',
    [
      'Có thể đồng ý hoàn toàn, không đồng ý, hoặc đồng ý một phần – miễn là nêu rõ ở mở bài và giữ nhất quán.',
      '"To what extent" cho phép quan điểm có mức độ (largely agree, partly agree).',
      'Không viết thesis kiểu "There are advantages and disadvantages" cho dạng này.',
    ],
    'Some people think that all university students should study whatever they like. To what extent do you agree or disagree?',
  ),
  TypeGuide(
    'discuss',
    'Discuss both views',
    'Thảo luận hai quan điểm (+ ý kiến)',
    'Đề nêu hai quan điểm và yêu cầu "Discuss both these views and give your own opinion."',
    'Mở bài (giới thiệu 2 quan điểm + ý kiến của bạn) → Thân bài 1 (quan điểm A + lý do) → Thân bài 2 (quan điểm B + lý do) → Kết bài (ý kiến của bạn).',
    [
      'Phải bàn đủ CẢ HAI quan điểm, mỗi quan điểm một đoạn với lý do và ví dụ.',
      'Nếu đề có "give your own opinion", ý kiến phải xuất hiện ở mở bài và kết bài.',
      'Dùng ngôn ngữ trung lập khi trình bày quan điểm không phải của mình: "Supporters of this view argue that…".',
    ],
    'Some people believe that children should start school at a very early age, while others think they should start later. Discuss both these views and give your own opinion.',
  ),
  TypeGuide(
    'advdis',
    'Advantages & Disadvantages',
    'Ưu điểm – Nhược điểm',
    '"What are the advantages and disadvantages…?" hoặc "Do the advantages outweigh the disadvantages?".',
    'Mở bài → Thân bài 1 (ưu điểm) → Thân bài 2 (nhược điểm) → Kết bài. Với dạng "outweigh", phải nêu rõ bên nào lớn hơn ngay ở mở bài.',
    [
      'Dạng "outweigh" thực chất là một dạng nêu quan điểm – cần đánh giá chứ không chỉ liệt kê.',
      'Mỗi ưu/nhược điểm nên được phát triển sâu (giải thích + ví dụ) thay vì liệt kê nhiều ý nông.',
    ],
    'More and more people are choosing to work from home. Do the advantages of this development outweigh the disadvantages?',
  ),
  TypeGuide(
    'problem',
    'Problem & Solution',
    'Vấn đề – Giải pháp',
    '"What problems does this cause? What solutions can you suggest?"',
    'Mở bài → Thân bài 1 (1–2 vấn đề, giải thích hậu quả) → Thân bài 2 (giải pháp tương ứng với từng vấn đề) → Kết bài.',
    [
      'Giải pháp phải khớp với vấn đề đã nêu – tránh đưa giải pháp chung chung.',
      'Nêu rõ ai thực hiện giải pháp (chính phủ, trường học, cá nhân) và vì sao nó hiệu quả.',
    ],
    'In many cities, traffic congestion is becoming a serious problem. What problems does this cause, and what measures could be taken to solve them?',
  ),
  TypeGuide(
    'cause',
    'Causes & Effects / Solutions',
    'Nguyên nhân – Hệ quả / Giải pháp',
    '"What are the causes of this…? What are the effects / What can be done?"',
    'Mở bài → Thân bài 1 (nguyên nhân) → Thân bài 2 (hệ quả hoặc giải pháp, theo đúng câu hỏi thứ hai) → Kết bài.',
    [
      'Đọc kỹ câu hỏi thứ hai: hệ quả (effects) khác với giải pháp (solutions).',
      'Dùng cấu trúc nguyên nhân – kết quả đa dạng: result in, lead to, can be attributed to, stem from.',
    ],
    'Childhood obesity is increasing in many countries. What are the causes of this, and what can be done to address it?',
  ),
  TypeGuide(
    'twopart',
    'Two-part question',
    'Câu hỏi hai phần',
    'Đề có hai câu hỏi trực tiếp, ví dụ "Why is this happening? Is it a positive or negative development?".',
    'Mở bài (trả lời ngắn cả 2 câu) → Thân bài 1 (trả lời câu hỏi 1) → Thân bài 2 (trả lời câu hỏi 2) → Kết bài.',
    [
      'Trả lời đầy đủ CẢ HAI câu hỏi với độ sâu tương đương.',
      'Đây là dạng dễ lạc đề nhất nếu chỉ tập trung vào một câu hỏi.',
    ],
    'Nowadays many people choose to buy second-hand goods. Why do people do this? Should governments encourage it?',
  ),
  TypeGuide(
    'posneg',
    'Positive or negative development',
    'Xu hướng tích cực hay tiêu cực',
    '"Is this a positive or negative development?"',
    'Mở bài (quan điểm: chủ yếu tích cực/tiêu cực) → Thân bài 1 (mặt được nhấn mạnh) → Thân bài 2 (mặt còn lại / nhượng bộ) → Kết bài.',
    [
      'Giống dạng Opinion: cần phán đoán rõ ràng, không chỉ liệt kê mặt tốt – xấu.',
    ],
    'More people are now living alone than in the past. Is this a positive or negative development?',
  ),
  TypeGuide(
    'mixed',
    'Mixed / hybrid',
    'Dạng kết hợp',
    'Đề kết hợp nhiều yêu cầu (ví dụ: thảo luận + giải pháp, hoặc nguyên nhân + quan điểm).',
    'Liệt kê mọi yêu cầu của đề, phân bổ mỗi yêu cầu vào một đoạn thân bài, và nhắc lại tất cả trong mở bài và kết bài.',
    ['Gạch chân từng động từ yêu cầu trong đề (discuss, explain, suggest, give your opinion) để không bỏ sót.'],
    'Some people say that advertising encourages us to buy things we do not need. Others say it informs us about useful new products. Discuss both views. What measures could reduce the negative effects of advertising?',
  ),
];

const task1Guides = [
  TypeGuide(
    'line',
    'Line graph',
    'Biểu đồ đường',
    'Trục hoành là thời gian; mỗi đường là một đối tượng.',
    'Mở bài (paraphrase) → Overview (xu hướng chung + điểm nổi bật) → Thân bài 1 & 2 (nhóm các đường có xu hướng giống nhau, nêu điểm đầu – đỉnh – cuối, điểm giao nhau).',
    [
      'Dùng thì quá khứ cho dữ liệu đã qua, "is predicted/expected to" cho dự báo.',
      'Ngôn ngữ xu hướng: rise/increase/climb, fall/decline/drop, fluctuate, level off, peak at, reach a low of.',
    ],
    'The graph below shows the number of visitors to three museums between 2000 and 2020.',
  ),
  TypeGuide(
    'bar',
    'Bar chart',
    'Biểu đồ cột',
    'So sánh các nhóm (có thể theo thời gian hoặc không).',
    'Mở bài → Overview (nhóm cao nhất/thấp nhất, khác biệt lớn nhất) → 2 đoạn chi tiết nhóm dữ liệu theo đối tượng hoặc theo năm.',
    [
      'Nếu không có thời gian, tập trung vào so sánh (the highest, twice as many as, slightly fewer than).',
      'Nhóm các cột tương tự nhau để tránh mô tả từng cột.',
    ],
    'The chart below compares the average weekly hours spent on sport by men and women in four age groups.',
  ),
  TypeGuide(
    'pie',
    'Pie charts',
    'Biểu đồ tròn',
    'Thể hiện tỷ lệ phần trăm của một tổng thể; thường có 2 biểu đồ để so sánh hai năm.',
    'Mở bài → Overview (thành phần lớn nhất, thay đổi lớn nhất) → Thân bài theo nhóm tăng / nhóm giảm.',
    ['Dùng: account for, make up, constitute, a quarter, just under a third, the largest proportion.'],
    'The pie charts show how household spending was divided in one country in 1995 and 2025.',
  ),
  TypeGuide(
    'table',
    'Table',
    'Bảng số liệu',
    'Nhiều con số – thách thức là chọn lọc.',
    'Mở bài → Overview (giá trị cao/thấp nhất, xu hướng chung) → 2 đoạn chi tiết theo hàng hoặc theo cột.',
    ['Không liệt kê toàn bộ bảng – chọn số liệu nổi bật và so sánh.'],
    'The table shows library visits, book loans and e-book downloads in four cities in 2024.',
  ),
  TypeGuide(
    'mixed',
    'Mixed charts',
    'Biểu đồ kết hợp',
    'Hai dạng biểu đồ khác nhau về cùng một chủ đề.',
    'Mở bài (giới thiệu cả hai) → Overview (một ý chính cho mỗi biểu đồ) → mỗi biểu đồ một đoạn, có liên hệ giữa hai biểu đồ nếu hợp lý.',
    ['Không cần liên kết gượng ép hai biểu đồ; mô tả rõ từng biểu đồ là đủ.'],
    'The line graph shows visitor numbers to a coastal town, and the pie chart shows the reasons for visiting.',
  ),
  TypeGuide(
    'process',
    'Process diagram',
    'Quy trình',
    'Các bước của một quy trình sản xuất hoặc tự nhiên.',
    'Mở bài → Overview (số bước, điểm bắt đầu – kết thúc, quy trình tuyến tính hay chu trình) → 2 đoạn mô tả các bước theo thứ tự.',
    [
      'Quy trình nhân tạo: dùng câu bị động (is collected, is heated).',
      'Từ nối trình tự: first, next, after that, once, subsequently, finally.',
      'Không có số liệu – không cần so sánh.',
    ],
    'The diagram shows how rainwater is collected and treated for household use.',
  ),
  TypeGuide(
    'map',
    'Maps',
    'Bản đồ',
    'Thường so sánh một khu vực ở hai thời điểm.',
    'Mở bài → Overview (thay đổi tổng thể: hiện đại hóa, đô thị hóa, cái gì giữ nguyên) → 2 đoạn theo khu vực (phía bắc/nam) hoặc theo loại thay đổi.',
    [
      'Ngôn ngữ thay đổi: was demolished, was replaced by, was converted into, a new road was built.',
      'Ngôn ngữ vị trí: to the north of, next to, opposite, in the centre.',
    ],
    'The maps show a town centre in 2000 and today.',
  ),
  TypeGuide(
    'multi',
    'Multiple visuals',
    'Nhiều biểu đồ cùng loại',
    'Hai hoặc nhiều biểu đồ cùng dạng (ví dụ hai bảng) cần so sánh.',
    'Overview tổng hợp xu hướng của tất cả biểu đồ; thân bài chia theo biểu đồ hoặc theo đối tượng chung.',
    ['Tìm điểm chung và điểm khác nhau giữa các biểu đồ.'],
    'The charts show the percentage of people using online banking by age group in 2015 and 2025.',
  ),
];
