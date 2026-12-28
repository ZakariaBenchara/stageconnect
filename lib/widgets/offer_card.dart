import 'package:flutter/material.dart';

import '../models/internship_offer.dart';
import '../app_theme.dart';
import '../widgets/lagune.dart';

class OfferCard extends StatelessWidget {
  final InternshipOffer offer;
  final bool isFavorite;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;
  final bool compact;

  const OfferCard({
    super.key,
    required this.offer,
    this.isFavorite = false,
    this.onTap,
    this.onFavorite,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {

    final domain = offer.domain == 'Développement Web' ? 'Web' : offer.domain;

    return DecoratedBox(decoration: Lagune.panel(),
    child:
    Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(14,14,4,15,),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CompanyMark(offer.id),
              const SizedBox(width:12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      offer.company,
                      style: Lagune.caption,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      offer.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Lagune.item.copyWith(fontSize:15.5),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 7,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (!compact) BadgeLabel(domain),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: Lagune.muted,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                '${offer.location} · ${offer.durationMonths} mois',
                                style: Lagune.caption,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (onFavorite != null)
                IconButton(
                  tooltip: isFavorite
                      ? 'Retirer des favoris'
                      : 'Ajouter aux favoris',
                  onPressed: onFavorite,
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 21,
                    color: isFavorite ? Lagune.rose : Lagune.muted,
                  ),
                ),
            ],
          ),
        ),
      ),
    )
    );
  }
}
