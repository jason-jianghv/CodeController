//
//  ViewController.swift
//  Codex2026
//
//  Created by jianghui on 2026/8/28.
//

import UIKit

//class ViewController: UIViewController {
class ViewController: UIViewController {

  private struct CarouselItem {
    let title: String
    let description: String
    let iconName: String
    let gradientColors: [UIColor]
  }

  private let items: [CarouselItem] = [
    CarouselItem(
      title: "晨曦海岸",
      description: "清晨的第一缕阳光洒在沙滩上，海浪轻轻拍打着礁石，带来一整天的宁静与希望。",
      iconName: "sun.horizon.fill",
      gradientColors: [UIColor(red: 1.0, green: 0.72, blue: 0.45, alpha: 1), UIColor(red: 0.98, green: 0.45, blue: 0.38, alpha: 1)]
    ),
    CarouselItem(
      title: "翡翠森林",
      description: "参天古木遮天蔽日，林间小径蜿蜒向前，每一步都能听见大自然最纯粹的心跳。",
      iconName: "leaf.fill",
      gradientColors: [UIColor(red: 0.22, green: 0.68, blue: 0.45, alpha: 1), UIColor(red: 0.05, green: 0.42, blue: 0.35, alpha: 1)]
    ),
    CarouselItem(
      title: "星空旷野",
      description: "远离城市的喧嚣，仰望无垠星河，银河横跨天际，仿佛触手可及。",
      iconName: "sparkles",
      gradientColors: [UIColor(red: 0.18, green: 0.22, blue: 0.55, alpha: 1), UIColor(red: 0.05, green: 0.08, blue: 0.22, alpha: 1)]
    ),
    CarouselItem(
      title: "雪山之巅",
      description: "皑皑白雪覆盖峰峦，凛冽空气中透着壮美，站在高处，世界尽收眼底。",
      iconName: "mountain.2.fill",
      gradientColors: [UIColor(red: 0.55, green: 0.72, blue: 0.92, alpha: 1), UIColor(red: 0.28, green: 0.45, blue: 0.78, alpha: 1)]
    ),
  ]

  private var currentIndex = 0
  private var autoScrollTimer: Timer?

  private lazy var collectionView: UICollectionView = {
    let layout = UICollectionViewFlowLayout()
    layout.scrollDirection = .horizontal
    layout.minimumLineSpacing = 0

    let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
    collectionView.backgroundColor = .clear
    collectionView.isPagingEnabled = true
    collectionView.showsHorizontalScrollIndicator = false
    collectionView.delegate = self
    collectionView.dataSource = self
    collectionView.register(CarouselCell.self, forCellWithReuseIdentifier: CarouselCell.reuseIdentifier)
    collectionView.translatesAutoresizingMaskIntoConstraints = false
    return collectionView
  }()

  private let pageControl: UIPageControl = {
    let control = UIPageControl()
    control.currentPageIndicatorTintColor = .label
    control.pageIndicatorTintColor = .systemGray4
    control.translatesAutoresizingMaskIntoConstraints = false
    return control
  }()

  private let titleLabel: UILabel = {
    let label = UILabel()
    label.font = .systemFont(ofSize: 28, weight: .bold)
    label.textAlignment = .center
    label.numberOfLines = 0
    label.translatesAutoresizingMaskIntoConstraints = false
    return label
  }()

  private let descriptionLabel: UILabel = {
    let label = UILabel()
    label.font = .systemFont(ofSize: 16, weight: .regular)
    label.textColor = .secondaryLabel
    label.textAlignment = .center
    label.numberOfLines = 0
    label.translatesAutoresizingMaskIntoConstraints = false
    return label
  }()

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .systemBackground
    setupUI()
    updateText(for: 0)
    startAutoScroll()
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
      let size = CGSize(width: collectionView.bounds.width, height: collectionView.bounds.height)
      if layout.itemSize != size {
        layout.itemSize = size
        layout.invalidateLayout()
      }
    }
  }

  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    stopAutoScroll()
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    startAutoScroll()
  }

  private func setupUI() {
    pageControl.numberOfPages = items.count

    view.addSubview(collectionView)
    view.addSubview(pageControl)
    view.addSubview(titleLabel)
    view.addSubview(descriptionLabel)

    NSLayoutConstraint.activate([
      collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
      collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      collectionView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.42),

      pageControl.topAnchor.constraint(equalTo: collectionView.bottomAnchor, constant: 12),
      pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),

      titleLabel.topAnchor.constraint(equalTo: pageControl.bottomAnchor, constant: 28),
      titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
      titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

      descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
      descriptionLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
      descriptionLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
    ])
  }

  private func updateText(for index: Int) {
    guard items.indices.contains(index) else { return }
    let item = items[index]
    titleLabel.text = item.title
    descriptionLabel.text = item.description
    pageControl.currentPage = index
    currentIndex = index
  }

  private func startAutoScroll() {
    stopAutoScroll()
    autoScrollTimer = Timer.scheduledTimer(withTimeInterval: 3.5, repeats: true) { [weak self] _ in
      self?.scrollToNextPage()
    }
  }

  private func stopAutoScroll() {
    autoScrollTimer?.invalidate()
    autoScrollTimer = nil
  }

  private func scrollToNextPage() {
    guard items.count > 1 else { return }
    let nextIndex = (currentIndex + 1) % items.count
    let indexPath = IndexPath(item: nextIndex, section: 0)
    collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
    updateText(for: nextIndex)
  }
}

// MARK: - UICollectionView

extension ViewController: UICollectionViewDataSource, UICollectionViewDelegate {
  func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
    items.count
  }

  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
    guard let cell = collectionView.dequeueReusableCell(
      withReuseIdentifier: CarouselCell.reuseIdentifier,
      for: indexPath
    ) as? CarouselCell else {
      return UICollectionViewCell()
    }
    let item = items[indexPath.item]
    cell.configure(iconName: item.iconName, gradientColors: item.gradientColors)
    return cell
  }

  func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
    stopAutoScroll()
  }

  func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
    syncCurrentPage(from: scrollView)
    startAutoScroll()
  }

  func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
    syncCurrentPage(from: scrollView)
  }

  private func syncCurrentPage(from scrollView: UIScrollView) {
    let pageWidth = scrollView.bounds.width
    guard pageWidth > 0 else { return }
    let index = Int(round(scrollView.contentOffset.x / pageWidth))
    updateText(for: index)
  }
}

// MARK: - CarouselCell

private final class CarouselCell: UICollectionViewCell {
  static let reuseIdentifier = "CarouselCell"

  private let gradientLayer = CAGradientLayer()
  private let iconView = UIImageView()

  override init(frame: CGRect) {
    super.init(frame: frame)
    setupUI()
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    gradientLayer.frame = contentView.bounds
  }

  private func setupUI() {
    contentView.layer.cornerRadius = 20
    contentView.clipsToBounds = true

    gradientLayer.startPoint = CGPoint(x: 0, y: 0)
    gradientLayer.endPoint = CGPoint(x: 1, y: 1)
    contentView.layer.insertSublayer(gradientLayer, at: 0)

    iconView.contentMode = .scaleAspectFit
    iconView.tintColor = .white
    iconView.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(iconView)

    NSLayoutConstraint.activate([
      iconView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
      iconView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
      iconView.widthAnchor.constraint(equalToConstant: 88),
      iconView.heightAnchor.constraint(equalToConstant: 88),
    ])
  }

  func configure(iconName: String, gradientColors: [UIColor]) {
    gradientLayer.colors = gradientColors.map { $0.cgColor }
    iconView.image = UIImage(systemName: iconName)
  }
}
