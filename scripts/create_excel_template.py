#!/usr/bin/env python
"""
Excel 템플릿 생성 스크립트
각 모델별로 시트를 만들고 컬럼 헤더를 설정합니다.
"""

from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill
import os

def create_excel_template():
    """PyLadies Seoul 데이터용 Excel 템플릿 생성"""
    
    # Excel 파일 생성
    wb = Workbook()
    
    # 기본 시트 제거
    wb.remove(wb.active)
    
    # 1. Activity 시트
    activity_sheet = wb.create_sheet("Activity")
    activity_headers = [
        "title_ko", "title_en", "description_ko", "description_en", 
        "activity_type", "start_datetime", "end_datetime", 
        "location_name_ko", "location_name_en", "location_address", "location_url",
        "meeting_schedule_ko", "meeting_schedule_en", "is_recruiting", 
        "is_public", "is_featured"
    ]
    
    # 헤더 설정
    for col, header in enumerate(activity_headers, 1):
        cell = activity_sheet.cell(row=1, column=col, value=header)
        cell.font = Font(bold=True)
        cell.fill = PatternFill(start_color="CCCCCC", end_color="CCCCCC", fill_type="solid")
    
    # activity_type 선택값 설명 추가
    activity_sheet.cell(row=2, column=5, value="seminar, workshop, meetup, networking, study_group 중 선택")
    activity_sheet.cell(row=3, column=6, value="YYYY-MM-DD HH:MM:SS 형식 (예: 2024-03-15 14:00:00)")
    activity_sheet.cell(row=3, column=14, value="TRUE 또는 FALSE")
    
    # 2. Organizer 시트
    organizer_sheet = wb.create_sheet("Organizer")
    organizer_headers = [
        "name_ko", "name_en", "role_ko", "role_en", "bio_ko", "bio_en", 
        "email", "github", "linkedin", "order", "is_public"
    ]
    
    for col, header in enumerate(organizer_headers, 1):
        cell = organizer_sheet.cell(row=1, column=col, value=header)
        cell.font = Font(bold=True)
        cell.fill = PatternFill(start_color="CCCCCC", end_color="CCCCCC", fill_type="solid")
    
    organizer_sheet.cell(row=2, column=10, value="숫자 (표시 순서)")
    organizer_sheet.cell(row=2, column=11, value="TRUE 또는 FALSE")
    
    # 3. FAQ 시트
    faq_sheet = wb.create_sheet("FAQ")
    faq_headers = [
        "category", "question_ko", "question_en", "answer_ko", "answer_en", 
        "order", "is_public"
    ]
    
    for col, header in enumerate(faq_headers, 1):
        cell = faq_sheet.cell(row=1, column=col, value=header)
        cell.font = Font(bold=True)
        cell.fill = PatternFill(start_color="CCCCCC", end_color="CCCCCC", fill_type="solid")
    
    faq_sheet.cell(row=2, column=1, value="general, joining, participation, technical, contact 중 선택")
    faq_sheet.cell(row=2, column=6, value="숫자 (표시 순서)")
    faq_sheet.cell(row=2, column=7, value="TRUE 또는 FALSE")
    
    # 4. SocialMediaPlatform 시트
    social_sheet = wb.create_sheet("SocialMediaPlatform")
    social_headers = [
        "name_ko", "name_en", "url", "link_type", "icon_class", "order", "is_active"
    ]
    
    for col, header in enumerate(social_headers, 1):
        cell = social_sheet.cell(row=1, column=col, value=header)
        cell.font = Font(bold=True)
        cell.fill = PatternFill(start_color="CCCCCC", end_color="CCCCCC", fill_type="solid")
    
    social_sheet.cell(row=2, column=4, value="main_channel 또는 publication_platform")
    social_sheet.cell(row=2, column=5, value="예: fab fa-discord, fab fa-github")
    social_sheet.cell(row=2, column=6, value="숫자 (표시 순서)")
    social_sheet.cell(row=2, column=7, value="TRUE 또는 FALSE")
    
    # 5. ContributionOpportunity 시트
    contribution_sheet = wb.create_sheet("ContributionOpportunity")
    contribution_headers = [
        "type", "title_ko", "title_en", "description_ko", "description_en",
        "requirements_ko", "requirements_en", "contact_method_ko", "contact_method_en",
        "order", "is_open", "is_public"
    ]
    
    for col, header in enumerate(contribution_headers, 1):
        cell = contribution_sheet.cell(row=1, column=col, value=header)
        cell.font = Font(bold=True)
        cell.fill = PatternFill(start_color="CCCCCC", end_color="CCCCCC", fill_type="solid")
    
    contribution_sheet.cell(row=2, column=1, value="maker, speaker, study_leader, sponsor, volunteer, donor, other 중 선택")
    contribution_sheet.cell(row=2, column=10, value="숫자 (표시 순서)")
    contribution_sheet.cell(row=2, column=11, value="TRUE 또는 FALSE")
    contribution_sheet.cell(row=2, column=12, value="TRUE 또는 FALSE")
    
    # 6. ActivityPublication 시트 (선택사항)
    publication_sheet = wb.create_sheet("ActivityPublication")
    publication_headers = [
        "activity_title_ko", "platform_name_ko", "publication_url", "published_at"
    ]
    
    for col, header in enumerate(publication_headers, 1):
        cell = publication_sheet.cell(row=1, column=col, value=header)
        cell.font = Font(bold=True)
        cell.fill = PatternFill(start_color="CCCCCC", end_color="CCCCCC", fill_type="solid")
    
    publication_sheet.cell(row=2, column=1, value="Activity 시트의 title_ko와 일치해야 함")
    publication_sheet.cell(row=2, column=2, value="SocialMediaPlatform 시트의 name_ko와 일치해야 함")
    publication_sheet.cell(row=2, column=4, value="YYYY-MM-DD HH:MM:SS 형식")
    
    # 컬럼 너비 자동 조정
    for sheet in wb.worksheets:
        for column in sheet.columns:
            max_length = 0
            column_letter = column[0].column_letter
            for cell in column:
                try:
                    if len(str(cell.value)) > max_length:
                        max_length = len(str(cell.value))
                except:
                    pass
            adjusted_width = min(max_length + 2, 50)  # 최대 50으로 제한
            sheet.column_dimensions[column_letter].width = adjusted_width
    
    # 파일 저장
    output_path = "/Users/luna/Projects/pyladies-seoul/data/pyladies_data_template.xlsx"
    wb.save(output_path)
    print(f"Excel 템플릿이 생성되었습니다: {output_path}")
    
    print("\n📋 사용 방법:")
    print("1. 각 시트에 해당하는 데이터를 입력하세요")
    print("2. 날짜/시간: YYYY-MM-DD HH:MM:SS 형식 (예: 2024-03-15 14:00:00)")
    print("3. Boolean: TRUE 또는 FALSE")
    print("4. 선택값들은 각 시트 2번째 행에 설명되어 있습니다")
    print("5. 데이터 입력 후 load_excel_data.py 스크립트로 DB에 로드할 수 있습니다")

if __name__ == "__main__":
    # 데이터 폴더가 없으면 생성
    os.makedirs("/Users/luna/Projects/pyladies-seoul/data", exist_ok=True)
    create_excel_template()
